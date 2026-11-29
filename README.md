# Site web de l'ALISP : [alisp.fr](https://alisp.fr)

[![Netlify Status](https://api.netlify.com/api/v1/badges/88cb3dd1-0c14-4942-bff9-2b6f7353b1b8/deploy-status)](https://app.netlify.com/sites/alisp/deploys) [![License: CC BY 4.0](https://img.shields.io/badge/license-CC%20BY%204.0-blue)](LICENSE.md)

Le site est généré avec [Quarto](https://quarto.org/) et hébergé sur [Netlify](https://www.netlify.com/).

Pour alimenter le site, aller sur [alisp.fr/admin](https://alisp.fr/admin) puis se connecter avec le compte **alisp59**.

Le site se met à jour automatiquement quelques secondes après chaque sauvegarde.

## Administration

La connexion au CMS (`alisp.fr/admin`) passe par un proxy OAuth.
Les valeurs ci-dessous datent d'avril 2026 : côté Cloudflare et GitHub, elles n'ont pas été revérifiées.

- Proxy : Cloudflare Worker `sveltia-cms-auth.asso-isp-lille.workers.dev` (compte Cloudflare `asso-isp-lille`), déployé depuis le projet `sveltia/sveltia-cms-auth`
- Variables du worker : `GITHUB_CLIENT_ID`, `GITHUB_CLIENT_SECRET`, `ALLOWED_DOMAINS` (`alisp.fr`)
- OAuth App GitHub : enregistrée sur le compte `alisp59`, callback `https://sveltia-cms-auth.asso-isp-lille.workers.dev/callback`
