
# Monitoring (Prometheus + Grafana) — Golden Signals Observability (Real “Ops” Scenario)

In real Ops work, I don’t wait for users to complain. I set up **Prometheus + Grafana** so I can see problems early and react fast using the **Golden Signals**:

- **Latency** (is it getting slow?)
- **Traffic** (how much load is coming in?)
- **Errors** (are requests failing?)
- **Saturation** (is CPU/memory getting maxed out?)

This project uses `kube-prometheus-stack`, so I get:
- **Built-in cluster dashboards + alerts** (nodes, pods, CPU/memory)
- My own **Golden Signals dashboards + alerts** for the demo app
- **Slack notifications** via Alertmanager

---

## Problem

A lot of environments feel “fine” until they suddenly aren’t:

- Latency spikes start, but nobody notices until users complain
- Error rate increases (5xx / timeouts), but we don’t have visibility
- CPU/memory saturation causes slow performance, restarts, or evictions
- No clear dashboards to tell me what’s happening right now

So the goal is:

**Is the app healthy right now? If not — is it latency, traffic, errors, or saturation?**

---

## Solution

I built an observability setup using:

- **Prometheus** (scrapes + stores metrics)
- **Grafana** (dashboards + alerts UI)
- **Alertmanager** (sends alerts to Slack)
- **kube-prometheus-stack** (CRDs + dashboards + cluster alerts)
- **Demo app** exposing **`/metrics`**

What I monitor (2 layers):
1) **Cluster health** (nodes, pods, CPU/memory)
2) **App Golden Signals** (requests, errors, latency)

---

## Architecture Diagram

![Architecture Diagram](screenshots/architecture.png)

> This diagram shows a monitoring flow where users hit the app, **Prometheus scrapes its `/metrics`**, **Grafana visualizes and triggers alerts**, and **Alertmanager sends those alerts to Slack**.


---

## Step-by-step CLI 

> **Important:** Install `kube-prometheus-stack` **before** applying any `ServiceMonitor`.
> `ServiceMonitor` only works after the **CRDs** exist.
CRDs = Custom Resource Definitions.

In simple terms: CRDs add new “custom Kubernetes objects” to your cluster (new kinds that Kubernetes doesn’t have by default).

> **Tools:** `kubectl`, `helm`
> **Cluster:** Minikube / EKS / any Kubernetes cluster

---

### 0) Create folders (repo structure)

```bash
mkdir -p screenshots demo-app alerts
```

---

### 1) Install Prometheus + Grafana stack FIRST (kube-prometheus-stack)

#### 1a) Create monitoring namespace, Apply Slack webhook Secret, Apply Alertmanager config Secret

```bash
kubectl create namespace monitoring || true

kubectl apply -f alerts/slack-api-url-secret.yaml

kubectl apply -f alerts/alertmanager-config.yaml


```

#### 1b) Add Helm repo

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
```

#### 1c) Install kube-prometheus-stack with Helm values (file #kube-prometheus-values.yaml)

```bash
helm install monitoring prometheus-community/kube-prometheus-stack \
  -n monitoring \
  -f kube-prometheus-values.yaml

```

Wait for pods:

```bash
kubectl get pods -n monitoring
kubectl get pods -n monitoring -w

```

**Screenshot — Monitoring pods ready**
![Monitoring pods ready](screenshots/01-monitoring-pods-ready.png)

---

#### Verify : Secret mount exists

```bash
kubectl -n monitoring exec -it alertmanager-monitoring-kube-prometheus-alertmanager-0 \
  -c alertmanager -- sh -c 'ls -la /etc/alertmanager/secrets/slack-api-url && ls -la /etc/alertmanager/secrets/slack-api-url/slack_api_url'
```  


---


#### 1d) Confirm ServiceMonitor CRD exists (proof)

```bash
kubectl get crd | grep servicemonitors
kubectl api-resources | grep -i servicemonitor
```

**Screenshot — ServiceMonitor CRD present (proof)**
![ServiceMonitor CRD](screenshots/02-servicemonitor-crd.png)

---

### 2) Access Prometheus + Grafana

#### 2a) List monitoring services (names vary by cluster)

```bash
kubectl get svc -n monitoring
```

We’ll usually see:

* Prometheus: `monitoring-kube-prometheus-prometheus`
* Alertmanager: `monitoring-kube-prometheus-alertmanager`
* Grafana: `monitoring-grafana`

#### 2b) Prometheus port-forward

```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
```

Open:

* `http://localhost:9090`

Go to:

* **Status → Targets** (later you’ll confirm demo app target is UP)

**Screenshot — Prometheus UI open**
![Prometheus UI](screenshots/03-prometheus-ui.png)

#### 2c) Grafana port-forward + login

Get Grafana admin password:

```bash
kubectl get secret -n monitoring monitoring-grafana \
  -o jsonpath="{.data.admin-password}" | base64 --decode
echo
```

Port-forward:

```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
```

Open:

* `http://localhost:3000`

Login:

* Username: `admin`
* Password: (decoded secret)

**Screenshot — Grafana login**
![Grafana login](screenshots/04-grafana-login.png)

---

### 3) Deploy the demo app (NOW ServiceMonitor will work)

#### 3a) Create demo namespace

```bash
kubectl create namespace demo || true
kubectl get ns | grep demo
```

#### 3b) Apply demo app manifests

Repo files:

* `demo-app/deployment.yaml`
* `demo-app/service.yaml`
* `demo-app/servicemonitor.yaml`

```bash
kubectl apply -f demo-app/ -n demo
kubectl get pods -n demo
kubectl get svc -n demo
kubectl get servicemonitor -n demo
```

**Important: ServiceMonitor label**
The `demo-app/servicemonitor.yaml` should include this so it matches the Helm release name:

```yaml
metadata:
  labels:
    release: monitoring
```

**Screenshot — Demo app pods + service + ServiceMonitor created**
![Demo app running](screenshots/05-demo-app-running.png)

#### 3c) Verify app is reachable + metrics work

Port-forward:

```bash
kubectl port-forward -n demo svc/demo-metrics-app 8080:80
```

Open:

* `http://localhost:8080`
* `http://localhost:8080/metrics`

**Screenshot — Demo app + /metrics endpoint**
![Demo metrics](screenshots/06-demo-app-metrics.png)

---

### 4) Verify Prometheus is scraping the demo app

In Prometheus UI, run:

```promql
up
```

Look for your demo app target (example: `demo-metrics-app`).
Then run:

```promql
http_requests_total
```

If you see results: ✅ app metrics are coming in.

**Screenshot — Prometheus targets show demo app UP**
![Targets UP](screenshots/07-prometheus-targets-up.png)

---

### 5) Cluster Health dashboards + alerts (nodes, pods, CPU/memory)

This project includes **cluster dashboards + alerts** automatically from `kube-prometheus-stack`.

#### 5a) Cluster dashboards (Grafana)

In Grafana:

* **Dashboards → Browse**

* Search these (names may vary slightly):

* Cluster resource health (CPU/memory/pods):

* **Kubernetes / Compute Resources / Cluster**

* **Kubernetes / Compute Resources / Namespace (Pods)**

* **Kubernetes / Compute Resources / Namespace (Workloads)**

* **Kubernetes / Compute Resources / Node (Pods)**

* **Kubernetes / Compute Resources / Pod**

* **Kubernetes / Compute Resources / Workload**

* **Kubernetes / Compute Resources / Multi-Cluster**



* **Node Exporter / Nodes**

**Screenshot — Cluster dashboards list**
![Cluster dashboards list](screenshots/08-cluster-dashboards-list.png)

**Screenshot — Node CPU/Memory dashboard** (open: Kubernetes / Compute Resources / Node (Pods))
![Node dashboard](screenshots/09-node-cpu-mem-dashboard.png)

**Screenshot — Pods CPU/Memory + restarts dashboard** (open: Kubernetes / Compute Resources / Pod)
![Pods dashboard](screenshots/10-pods-dashboard.png)

#### 5b) Cluster alert rules exist (PrometheusRule objects)
> This proves the stack installed **cluster alert rules** (nodes/pods/kubelet/etc.) in the `monitoring` namespace.

> List all PrometheusRule objects:
```bash
kubectl get prometheusrules -n monitoring
```

> Pick one rule name and inspect:

* **monitoring-kube-prometheus-kubelet.rules**

* **monitoring-kube-prometheus-node-exporter.rules**

* **monitoring-kube-prometheus-general.rules**

* **monitoring-kube-prometheus-kubernetes-system-kubelet**

> Those built-in rules cover things like:

* **NodeNotReady / NodeDown**

* **CPU / memory pressure**

* **PodCrashLooping / PodNotReady**

* **Deployment replicas mismatch**

* **kubelet / apiserver / etcd alerts**

```bash
kubectl describe prometheusrule -n monitoring <RULE_NAME> | head -n 140
kubectl describe prometheusrule -n monitoring monitoring-kube-prometheus-kubelet.rules | head -n 140
```

**Screenshot — Cluster alert rules present**
![Cluster rules](screenshots/11-cluster-alert-rules.png)

---

### 6) Build Golden Signals dashboard (Grafana)

In Grafana:

* **Dashboards → New → New dashboard**
* Add panels using these PromQL queries:

#### Traffic (RPS)

```promql
sum(rate(http_requests_total[2m]))
```

#### Errors (5xx)

```promql
sum(rate(http_requests_total{status=~"5.."}[2m]))
```

#### Latency (p95)

```promql
histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[5m])) by (le))
```

#### Saturation — CPU (node)

```promql
100 - (avg by (instance)(rate(node_cpu_seconds_total{mode="idle"}[2m])) * 100)
```

#### Saturation — Memory (node)

```promql
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
```

**Screenshot — Golden Signals dashboard panels**
![Golden Signals dashboard](screenshots/12-golden-signals-dashboard.png)

---

### 7) Add Golden Signals alert rules (app thresholds)

Apply alert rules (example file: `alerts/prometheus-rule-golden-signals.yaml`):

```bash
kubectl apply -f alerts/prometheus-rule-golden-signals.yaml
kubectl get prometheusrules -n monitoring
```

**Screenshot — Golden Signals rules created**
![Golden Signals rules](screenshots/13-golden-alert-rules-created.png)

---

### 8a) Check Set up Slack alerting (Alertmanager → Slack) + simulate a Slack alert

Alerts are only useful if they reach people. So I wire Alertmanager to **Slack** first.



**Screenshot — Alertmanager Slack config applied**
![Alertmanager Slack config](screenshots/14-alertmanager-slack-config.png)

#### 8b) Simulate a Slack alert (manual test)

Port-forward Alertmanager:

```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-stack-alertmanager 9093:9093
```

Send a test alert:

```bash
curl -X POST -H "Content-Type: application/json" \
  -d '[
    {
      "labels": {
        "alertname": "DemoSlackAlert",
        "severity": "critical",
        "namespace": "demo"
      },
      "annotations": {
        "summary": "Slack alert test from my monitoring project",
        "description": "Manual Alertmanager test to prove Slack notifications work."
      },
      "startsAt": "'"$(date -Iseconds)"'"
    }
  ]' \
  http://localhost:9093/api/v2/alerts
```

**Screenshot — Slack alert received (proof)**
![Slack alert proof](screenshots/15-slack-alert-message.png)

---

### 9) Test monitoring by generating traffic + stress (make real alerts fire)

Now Slack is wired, so when alerts fire, I see them in real time.

#### 9a) Generate traffic

```bash
while true; do curl -s http://localhost:8080 >/dev/null; done
```

#### 9b) Create CPU pressure (optional)

```bash
kubectl run cpu-burn --image=busybox -n demo --restart=Never -- sh -c "while true; do :; done"
```

Watch dashboards + alerts, then clean up:

**Screenshot — Dasborad CPU pressure proof**
![Dasborad CPU pressure ](screenshots/16-dasborad-CPU-pressure.png)


---

```bash
kubectl delete pod cpu-burn -n demo
```

Check:

* Prometheus → **Alerts**
* Grafana → **Alerting**
* Slack channel (`#alerts`)


**Screenshot — Alert firing proof**
![Alert firing](screenshots/17-alert-firing.png)


---

## Outcome

After this setup:

* I can monitor my Kubernetes environment with real dashboards
* I have **built-in cluster dashboards + alerts** (nodes/pods/CPU/memory)
* I built Golden Signals dashboards for the app (latency/traffic/errors/saturation)
* I proved alerting works:

  * alerts show in Prometheus/Grafana
  * alerts notify Slack

---

## Troubleshooting

### ServiceMonitor error: “no matches for kind ServiceMonitor”

This means you applied ServiceMonitor **before** installing `kube-prometheus-stack`.

Fix:

1. Install stack first
2. Confirm CRD exists:

```bash
kubectl get crd | grep servicemonitors
```

### Prometheus is not scraping my ServiceMonitor

Common cause: missing label.

Your ServiceMonitor must have:

```yaml
metadata:
  labels:
    release: monitoring
```

Check:

```bash
kubectl describe servicemonitor -n demo demo-metrics-app
```

### Targets are DOWN

Check:

* metrics endpoint works
* ServiceMonitor selector matches service labels
* service port name matches ServiceMonitor endpoint port name

```bash
kubectl get svc -n demo -o yaml | sed -n '1,120p'
kubectl get endpoints -n demo demo-metrics-app
curl -s http://localhost:8080/metrics | head
```

### Slack alert not showing up

1. Secret exists:

```bash
kubectl get secret -n monitoring alertmanager-slack
```

2. Alertmanager logs:

```bash
ALERT_POD=$(kubectl get pods -n monitoring -o name | grep alertmanager | head -n 1 | cut -d/ -f2)
kubectl logs -n monitoring "$ALERT_POD" --tail=200
```

3. Re-test manual curl in Step 8d.

---

## Tools Used

* Kubernetes (Minikube/EKS)
* Helm
* Prometheus
* Grafana
* Alertmanager
* kube-prometheus-stack
* Slack Incoming Webhook


