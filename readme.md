# Development

```bash
docker compose run --rm -it -p 3000:3000 console-dev bash
```

# Run Application

change env.example to .env

```
docker compose up keycloak -d
```

Setup the realm, fill the .env

and now:

```
docker compose up -d
```

## Browser

http://localhost:3000