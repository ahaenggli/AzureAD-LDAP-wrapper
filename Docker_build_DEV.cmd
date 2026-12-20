@echo off

REM multiarch-dev
echo "Build DEV as multiarch"
pause

docker run --privileged --rm tonistiigi/binfmt --install all
docker buildx build --no-cache --platform linux/amd64,linux/arm64 -t docker.io/ahaen/azuread-ldap-wrapper:dev .

pause