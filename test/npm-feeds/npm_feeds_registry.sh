#!/bin/bash
set -e
source dev-container-features-test-lib

POST_CREATE=/usr/local/share/npm-feeds/post-create.sh

check "scope1 registry mapping written" bash -c "npm config get '@scope1:registry' | grep -i pkgs.example.com"
check "scope2 registry mapping written" bash -c "npm config get '@scope2:registry' | grep -i npm2.example.com"
# The global npm config belongs to one Node version, so the mapping must not depend on it.
check "mapping survives a Node version switch" bash -c "npm --globalconfig /dev/null config get '@scope1:registry' | grep -qxF https://pkgs.example.com/npm/registry/"
check "post-create script exists and is executable" test -x "$POST_CREATE"
check "feeds.conf written with 3 columns" bash -c "awk -F'\t' 'NF==3' /usr/local/share/npm-feeds/feeds.conf | wc -l | grep -qx 3"
check "scope1 auth token written" bash -c "grep -q '_authToken=pat-for-scope1' ~/.npmrc"
check "scope2 auth token written" bash -c "grep -q '_authToken=pat-for-scope2' ~/.npmrc"
check "auth token safely updated" bash -c "TEST_TOKEN_2='pat&updated' bash $POST_CREATE >/dev/null && grep -qxF '//npm2.example.com/registry/:_authToken=pat&updated' ~/.npmrc"
check "updated auth token not duplicated" bash -c "grep -cF '//npm2.example.com/registry/:_authToken=' ~/.npmrc | grep -qx 1"
check "user npm config is private" bash -c "test \"\$(stat -c '%a' ~/.npmrc)\" = 600"

# Installs a package of @localscope and compares what the client really sends to the registry
# in the feed's URL: this covers both the mapping and the token.
cat > /tmp/check-client.js << 'JS'
const { spawn } = require("child_process");
const cwd = require("fs").mkdtempSync("/tmp/client-");
let authorization = "no request";
const registry = require("http").createServer((request, response) => {
	authorization = request.headers.authorization;
	response.writeHead(404).end("{}");
});
registry.listen(4873, () => {
	spawn(process.argv[2], ["add", "@localscope/pkg"], { cwd, stdio: "ignore" }).on("close", () => {
		console.log(`Authorization: ${authorization}`);
		process.exit(authorization === `Bearer ${process.env.TEST_TOKEN_3}` ? 0 : 1);
	});
});
JS
check "npm sends the token to the private registry" node /tmp/check-client.js npm
check "pnpm sends the token to the private registry" node /tmp/check-client.js pnpm

# A symlink stands in for a bind mount too: both break if the file is replaced instead of edited.
check "symlinked npm config is kept and updated" bash -c "
	mkdir -p ~/dotfiles && mv ~/.npmrc ~/dotfiles/npmrc && ln -s dotfiles/npmrc ~/.npmrc
	echo 'save-exact = true' >> ~/dotfiles/npmrc
	TEST_TOKEN_1=pat-in-dotfiles bash $POST_CREATE >/dev/null
	test -L ~/.npmrc && grep -q '_authToken=pat-in-dotfiles' ~/dotfiles/npmrc && grep -qx 'save-exact = true' ~/dotfiles/npmrc"
check "no temporary files are left behind" bash -c "test -z \"\$(ls -d ~/.npmrc.* 2>/dev/null)\""

reportResults
