# Environment Configuration

Create the local file from the official `.env.example` with:

```powershell
.\scripts\setup-local.ps1
```

The script writes `.env`, which is already ignored by Git, and creates the ignored `uploads/` directory. It generates unique local `JWT_SECRET` and `ENCRYPTION_KEY` values and does not print them. The script refuses to overwrite an existing `.env`; back up any existing local settings before making a replacement.

## Local Values

| Variable                              | Local value/purpose                                                                               |
| ------------------------------------- | ------------------------------------------------------------------------------------------------- |
| `DATABASE_URL`                        | `postgresql://postiz-local:postiz-local-pwd@localhost:5432/postiz-db-local` (matches dev Compose) |
| `REDIS_URL`                           | `redis://localhost:6379`                                                                          |
| `TEMPORAL_ADDRESS`                    | `localhost:7233`                                                                                  |
| `MAIN_URL`                            | `http://localhost:4200`                                                                           |
| `FRONTEND_URL`                        | `http://localhost:4200`                                                                           |
| `NEXT_PUBLIC_BACKEND_URL`             | `http://localhost:3000`                                                                           |
| `BACKEND_INTERNAL_URL`                | `http://localhost:3000`                                                                           |
| `STORAGE_PROVIDER`                    | `local`                                                                                           |
| `UPLOAD_DIRECTORY`                    | Absolute workspace path ending in `postiz-app/uploads`                                            |
| `NEXT_PUBLIC_UPLOAD_STATIC_DIRECTORY` | `uploads` (served through the app's local `/uploads/*` route)                                     |
| `JWT_SECRET`                          | Cryptographically generated local-only secret                                                     |
| `ENCRYPTION_PROVIDER`                 | `local`                                                                                           |
| `ENCRYPTION_KEY`                      | Cryptographically generated local-only secret                                                     |
| `IS_GENERAL`                          | `true`, as required by the current application setup                                              |
| `DISABLE_REGISTRATION`                | `false` for local team account creation                                                           |

`NODE_ENV` is set to `development`. The official template's optional email, AI, social platform OAuth, cloud storage, analytics, and payment credentials remain unset. With the email provider unset, local accounts activate automatically. No provider subscription or approval checks are bypassed: AI-assisted features and real social publishing are unavailable until the team supplies valid provider credentials and configures public OAuth callbacks as required by each provider.

## Secret Handling

- Do not commit `.env`, copied secrets, database dumps, or real social credentials.
- Keep `.env.example` as the non-secret reference; update the bootstrap script if required local values change.
- Generate a separate `.env` and independent secrets for each developer machine.
- Use only loopback URLs for this development stack. Do not expose its ports publicly.
- Do not place production tokens or user data in this local environment.
