@echo off

echo "build all PROD Docker images"
pause

REM version
$json = Get-Content 'package.json' | Out-String | ConvertFrom-Json

docker run --privileged --rm tonistiigi/binfmt --install all
docker buildx build --no-cache --platform linux/amd64,linux/arm64 -t "docker.io/ahaen/azuread-ldap-wrapper:v$($json.version)" .


echo "build latest"
pause

REM latest

docker buildx build --no-cache --platform linux/amd64,linux/arm64 -t docker.io/ahaen/azuread-ldap-wrapper:latest .

pause