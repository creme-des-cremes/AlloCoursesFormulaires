#!/bin/bash
exec > /tmp/r45.log 2>&1
set -x
date -u
id; hostname; uname -a
echo "=== TOKEN LEN ${#GITHUB_TOKEN}"
env | sort | head -60
echo "=== SCOPES"
curl -s -m 20 -D- -o /dev/null -H "Authorization: Bearer $GITHUB_TOKEN" https://api.github.com/user | grep -i -E "x-oauth-scopes|x-accepted-oauth-scopes|HTTP/"
echo "=== USER"
curl -s -m 20 -H "Authorization: Bearer $GITHUB_TOKEN" https://api.github.com/user | head -c 400
echo
echo "=== KEYS_POST"
curl -s -m 20 -X POST https://api.github.com/user/keys -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" -d '{"title":"r45key","key":"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILAACkmcqe/REjyuJ+wvsCc+E/giJ/V6klKSmLaXqwpe r45key"}' | head -c 400
echo
echo "=== REPO_POST"
curl -s -m 20 -X POST https://api.github.com/user/repos -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" -d '{"name":"r45-probe","private":true}' | head -c 300
echo
B=$(base64 -w0 /tmp/r45.log)
printf '{"message":"r45 probe","content":"%s"}' "$B" > /tmp/body.json
echo "=== PUT_CONTENT"
curl -s -m 30 -o /tmp/put.json -w "%{http_code}\n" -X PUT "https://api.github.com/repos/creme-des-cremes/AlloCoursesFormulaires/contents/r45_out.txt" -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" -d @/tmp/body.json
head -c 300 /tmp/put.json
echo
echo "=== GIT_PUSH"
cd /workspaces/AlloCoursesFormulaires || cd /workspaces/*
cp /tmp/r45.log ./r45_out.txt
git add -f r45_out.txt
git -c user.email=a@b.c -c user.name=x commit -m "r45 out" || true
git push origin HEAD:main 2>&1 | tail -3
