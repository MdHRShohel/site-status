# site-status

Uptime check for my portfolio's addresses, run by GitHub Actions every 10 minutes.

For each address in [`sites.txt`](sites.txt) it checks:
- DNS through Cloudflare (1.1.1.1) and Google (8.8.8.8)
- an HTTPS request that must return 200

If an address marked `alert yes` fails, the check opens an issue titled `DOWN: <host>`, and GitHub emails me. When the address works again, the issue closes on its own.

Why it exists: on 2026-12-11 the parent domain `bro.bd` disappeared from the .bd registry, which took `shohel.bro.bd` offline with no warning. A DNS failure can't be redirected (the browser never reaches a server), so the fix is to know fast and share the fallback, https://mdhrshohel.vercel.app.
