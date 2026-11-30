# Deploy and Host Logto with Railway

Logto is an open-source authentication and identity platform for apps and SaaS products: sign-in and sign-up flows, social and enterprise SSO, MFA, organizations and role-based access, all over OpenID Connect and OAuth 2.0. This template runs Logto 1.46 with Postgres on Railway and puts the admin console behind its own login gateway.

## About Hosting Logto

Logto (MPL-2.0) gives your applications a hosted, customizable sign-in experience and SDKs for web, mobile and backend frameworks. You register applications, choose sign-in methods (password, passkeys, e-mail or SMS codes, Google, GitHub, Microsoft and more), enable MFA, and manage users, organizations, roles and API resources from the admin console or the Management API. Self-hosting keeps user data in your own Postgres database. One Logto process serves two endpoints: the user-facing OIDC endpoint (port 3001) and the admin console with its own admin tenant (port 3002). On Railway the first gets a public domain directly; the console is published through a small Caddy gateway with HTTP basic auth.

## Common Use Cases

- Add sign-in, sign-up and MFA to a web or mobile app with Logto's SDKs
- Multi-tenant B2B SaaS with organizations, roles and enterprise SSO (SAML/OIDC)
- Central identity for internal tools over OpenID Connect
- Machine-to-machine API authorization with OAuth 2.0 client credentials

## Dependencies for Logto Hosting

- Logto 1.46.0 (official `svhd/logto` image, pinned by digest)
- PostgreSQL 18 (Railway Postgres)
- Caddy 2.11 (gateway for the admin console)

### Deployment Dependencies

- Documentation: https://docs.logto.io/
- Self-hosting guide: https://docs.logto.io/logto-oss/get-started-with-oss
- Source: https://github.com/logto-io/logto
- SDKs and integrations: https://docs.logto.io/quick-starts

### Implementation Details

| Service | What it does | Public |
|---|---|---|
| Logto | OIDC/OAuth endpoint, sign-in experience, Management API (port 3001); admin console on private port 3002 | Yes |
| Console | Caddy gateway with basic auth in front of the admin console | Yes |
| Postgres | Users, applications, configuration (volume) | No |

**First login:** open the Console service's domain. The browser asks for the gateway login: user `CONSOLE_USERNAME` (`admin`) and the generated `CONSOLE_PASSWORD` from the Console service variables. Logto then shows its own welcome page: create your Logto admin account there. Because the gateway protects the console, nobody else can reach that page first. Rotate the gateway password by changing `CONSOLE_PASSWORD` and redeploying the Console service.

**Your apps:** use the Logto service domain as the endpoint in Logto SDKs; the OIDC issuer is `https://{logto-domain}/oidc`. Users never see the console domain.

**E-mail and SMS:** Logto sends verification codes through connectors (SendGrid, Postmark, Mailgun, AWS SES, Twilio, SMTP). HTTP-based e-mail connectors work on every Railway plan; SMTP needs Pro.

**Custom domains:** set `ENDPOINT` (Logto) and `ADMIN_ENDPOINT` to the new URLs and redeploy Logto.

**Upgrades:** change the image tag and digest of the Logto service. Logto changes its database schema between versions: after upgrading, run `npm run cli db alteration deploy {version}` in the Logto service shell as described in Logto's upgrade guide, and back up Postgres first.

### Why Deploy Logto on Railway?

Railway runs Logto, its database and the console gateway as one private project with HTTPS domains and persistent Postgres storage. You get a self-hosted Auth0-style identity platform for your apps in minutes, with the admin console protected from the first second.
