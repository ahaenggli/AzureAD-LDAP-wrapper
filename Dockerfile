FROM node:26-alpine AS build
ENV NODE_ENV="production"
RUN apk update && apk upgrade npm nodejs

WORKDIR /app
COPY --chown=node:node . .

RUN npm ci --omit=dev \
    && npm prune --omit=dev
RUN npm audit fix --force
RUN npm uninstall tar

FROM node:26-alpine AS final
RUN apk add --no-cache tini su-exec
RUN apk update && apk upgrade nodejs
RUN apk upgrade -U --no-cache
RUN apk del npm

ENV NODE_ENV="production"
ENV LDAP_DOMAIN="example.com"
ENV LDAP_BINDUSER="username|password"
ENV LDAP_PORT="13389"
ENV LDAP_DEBUG="false"
ENV LDAP_ALLOWCACHEDLOGINONFAILURE="true"
ENV LDAP_READONLY="false"
ENV LDAP_SAMBANTPWD_MAXCACHETIME="-1"
#ENV AZURE_APP_ID="*secret*"
#ENV AZURE_TENANTID="*secret*"
#ENV AZURE_APP_SECRET=""  # Use either AZURE_APP_SECRET or certificate authentication
#ENV AZURE_APP_CERTIFICATE_PATH="/path/to/certificate.pem"  # Alternative to AZURE_APP_SECRET
#ENV AZURE_APP_CERTIFICATE_KEY_PATH="/path/to/private-key.pem"  # Required if using certificate auth
ENV LDAP_SYNC_TIME="30"
ENV DSM7="true"
ENV GRAPH_FILTER_USERS="userType eq 'Member'"
ENV GRAPH_FILTER_GROUPS="securityEnabled eq true"
ENV GRAPH_IGNORE_MFA_ERRORS="false"
ENV PUID=1000 
ENV PGID=1000

RUN mkdir -p /app && chown -R node:node /app
RUN mkdir -p /app/.cache && chown -R node:node /app/.cache
RUN echo "This file was created by the dockerfile. It should not exist on a mapped volume." > /app/.cache/IshouldNotExist.txt 

RUN apk add --no-cache shadow
WORKDIR /app
COPY --chown=node:node --from=build /app /app

EXPOSE 13389
RUN ["chmod", "+x", "/app/entrypoint.sh"]
ENTRYPOINT ["/app/entrypoint.sh"]
