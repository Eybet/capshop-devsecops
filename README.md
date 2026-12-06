# CapShop – kit de démarrage

Projet fil rouge du module « Docker & Sécurité des conteneurs » (B3 Info Cybersécurité & Réseaux).

```
capshop/
├── api/            application Flask (app.py, requirements.txt, Dockerfile NAÏF à refaire)
├── web/            configuration nginx
├── db/             init.sql
├── monitoring/     prometheus.yml, promtail.yml, grafana-datasources.yml (fournis)
├── legacy/         image volontairement vulnérable (jalon 4)
├── scripts/        audit.sh, trivy.sh, check_stack.sh (fournis)
├── compose.yaml    squelette à compléter (jalon 2)
└── .env.example    à copier en .env
```

Suivez l'énoncé du TP, jalon par jalon. Ne lancez ce projet que sur une VM de formation.
