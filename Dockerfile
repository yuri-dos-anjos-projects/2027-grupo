# =============================================================================
#  Página de inscrição da aula de 23/12 (2027 Revelado): site estático em nginx,
#  no mesmo arranjo da /bfa-grupo (Coolify, Build Pack Dockerfile, porta 80).
#  O site/ e o nginx.conf saem de `python scripts/gerar.py` (a partir de config.py).
# =============================================================================
FROM nginx:1.27-alpine

# Trava: não publica com campo "PREENCHER" (pixel, grupo, atendimento, serviço).

ARG PERMITIR_PENDENTES=0

RUN rm -rf /usr/share/nginx/html/*
COPY site/ /usr/share/nginx/html/inscricao/
COPY nginx.conf /etc/nginx/conf.d/default.conf

RUN if [ "$PERMITIR_PENDENTES" != "1" ] && grep -rIl "PREENCHER" /usr/share/nginx/html/inscricao; then \
      echo "ERRO: ainda há campos PREENCHER em config.py. Preencha e rode python scripts/gerar.py." >&2; \
      exit 1; \
    fi

RUN nginx -t

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1/healthz >/dev/null 2>&1 || exit 1

CMD ["nginx", "-g", "daemon off;"]
