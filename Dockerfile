# All-in-one image for a public demo: the Control Center and the guard-service
# run together in one container (guard on 127.0.0.1:8001, dashboard on $PORT).
# Build context: the repository root.
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    APP_ROOT=/srv \
    GUARD_URL=http://127.0.0.1:8001 \
    EVENT_LOG=/data/events.jsonl \
    WALLET_DB=/data/wallet.db \
    APPROVALS_DB=/data/approvals.db \
    DEMO_MODE=1 \
    APPROVAL_TTL_SECONDS=300

WORKDIR /srv

# guard-service pins the same versions as the dashboard, plus PyJWT.
COPY guard-service/requirements.txt /tmp/requirements.txt
RUN python -m pip install --no-cache-dir -r /tmp/requirements.txt

# The dashboard finds the benchmark fixtures at ../agent-lab relative to its own folder.
COPY approval-dashboard/ /srv/approval-dashboard/
COPY guard-service/ /srv/guard-service/
COPY agent-lab/benchmark/cases.json /srv/agent-lab/benchmark/cases.json
COPY agent-lab/results/baseline.csv /srv/agent-lab/results/baseline.csv
COPY deploy/run_all.py /srv/run_all.py

RUN mkdir -p /data \
    && useradd --create-home --uid 10001 agentguard \
    && chown -R agentguard:agentguard /srv /data

USER agentguard

# Render and similar platforms set PORT; it defaults to 8002 locally.
EXPOSE 8002
CMD ["python", "/srv/run_all.py"]