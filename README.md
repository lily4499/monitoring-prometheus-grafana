
# Monitoring with Prometheus + Grafana

## Golden Signals Observability for Faster Incident Detection

## Context

In real operations work, I do not wait for users to tell me something is broken. I build monitoring that gives me visibility before small issues become real incidents.

For this project, I implemented **Prometheus + Grafana monitoring** to track the **Golden Signals** that matter most in production:

* **Latency** — is the application getting slow?
* **Traffic** — how much load is reaching the service?
* **Errors** — are requests failing?
* **Saturation** — are CPU and memory getting exhausted?

I used **kube-prometheus-stack** to deploy a complete monitoring foundation for Kubernetes, including built-in cluster dashboards, alerting components, and application-level metrics visibility. I also integrated **Slack notifications through Alertmanager** so alerts can reach the team in real time.



---

## Problem

Many environments look healthy until users start reporting problems. Without strong monitoring in place, teams usually discover issues too late.

Common challenges include:

* Latency increases without anyone noticing early
* Error rates rise, but there is no clear visibility into the cause
* CPU and memory pressure lead to degraded performance, restarts, or instability
* Teams lack a single dashboard that explains the current health of the application and the cluster
* Alerts either do not exist or are not routed to the right place

The core operational question becomes:

**Is the application healthy right now? If not, is the issue caused by latency, traffic, errors, or resource saturation?**

---

## Solution

To solve this, I built an observability workflow around:

* **Prometheus** for metrics collection and storage
* **Grafana** for dashboards and visual analysis
* **Alertmanager** for alert routing
* **Slack integration** for fast notification
* **kube-prometheus-stack** for Kubernetes monitoring components, dashboards, and rules
* A **demo application exposing `/metrics`** so Prometheus can scrape application metrics

I monitored the environment at two levels:

**1. Cluster health**

* Node health
* Pod health
* CPU and memory usage
* Built-in alerting rules from the monitoring stack

**2. Application Golden Signals**

* Request traffic
* Error rate
* Response latency
* Resource saturation

This gave me both **infrastructure visibility** and **application-level insight**, which is exactly what is needed during incident response.

---

## Architecture

![Architecture Diagram](screenshots/architecture.png)

This architecture shows the full monitoring path:

* Users send requests to the demo application
* The application exposes metrics through **`/metrics`**
* **Prometheus** scrapes and stores those metrics
* **Grafana** visualizes the data through dashboards
* **Alertmanager** sends important alerts to **Slack**
* The Kubernetes cluster itself is also monitored for node, pod, CPU, and memory health

This design gives me one place to answer operational questions quickly during an incident.

---

## Workflow

## 1. Deploy the monitoring stack

**Goal:** Establish a production-style observability foundation before monitoring the application itself.

I first deployed the monitoring stack so the cluster had Prometheus, Grafana, Alertmanager, dashboards, and the required CRDs for ServiceMonitor support.

**Screenshot — Monitoring pods ready**
![Monitoring pods ready](screenshots/01-monitoring-pods-ready.png)

**Screenshot — ServiceMonitor CRD present**
![ServiceMonitor CRD](screenshots/02-servicemonitor-crd.png)

---

## 2. Validate monitoring access

**Goal:** Confirm the monitoring tools are accessible and ready for investigation work.

After the stack was up, I verified access to the Prometheus and Grafana interfaces. This step matters because dashboards and targets are the first places I would go during an incident.

**Screenshot — Prometheus UI open**
![Prometheus UI](screenshots/03-prometheus-ui.png)

**Screenshot — Grafana login**
![Grafana login](screenshots/04-grafana-login.png)

---

## 3. Deploy the demo application with metrics enabled

**Goal:** Put a monitored workload in the cluster and expose measurable application behavior.

I then deployed the demo application along with its service and ServiceMonitor so Prometheus could discover and scrape it properly.

**Screenshot — Demo app pods, service, and ServiceMonitor created**
![Demo app running](screenshots/05-demo-app-running.png)

**Screenshot — Demo app and metrics endpoint working**
![Demo metrics](screenshots/06-demo-app-metrics.png)

---

## 4. Prove Prometheus is scraping live application metrics

**Goal:** Confirm metrics collection is working end-to-end.

Once the application was live, I validated that Prometheus could see the target and collect metrics successfully. This proves the monitoring pipeline is not just installed, but operational.

**Screenshot — Prometheus targets show demo app UP**
![Targets UP](screenshots/07-prometheus-targets-up.png)

---

## 5. Review built-in cluster dashboards and alert coverage

**Goal:** Gain immediate visibility into cluster health before focusing on application-specific signals.

Using the dashboards installed by kube-prometheus-stack, I reviewed the cluster from an operator’s perspective: nodes, pods, CPU, memory, and workload behavior.

**Screenshot — Cluster dashboards available**
![Cluster dashboards list](screenshots/08-cluster-dashboards-list.png)

**Screenshot — Node CPU and memory dashboard**
![Node dashboard](screenshots/09-node-cpu-mem-dashboard.png)

**Screenshot — Pod dashboard with workload visibility**
![Pods dashboard](screenshots/10-pods-dashboard.png)

**Screenshot — Cluster alert rules present**
![Cluster rules](screenshots/11-cluster-alert-rules.png)

This step demonstrates that I am not only monitoring my app, but also validating the health of the platform running it.

---

## 6. Build Golden Signals dashboards for the application

**Goal:** Create focused dashboards that help isolate application health issues fast.

I created dashboards specifically around the Golden Signals so I could quickly answer the most important operational questions:

* Is traffic increasing?
* Are errors rising?
* Is latency getting worse?
* Is the system saturating?

**Screenshot — Golden Signals dashboard panels**
![Golden Signals dashboard](screenshots/12-golden-signals-dashboard.png)

This is the part of the project that turns raw metrics into real operational decision-making.

---

## 7. Add alert rules for meaningful application thresholds

**Goal:** Move from passive visibility to active detection.

After dashboards were in place, I added Golden Signals alert rules so the system could notify me when conditions crossed meaningful thresholds.

**Screenshot — Golden Signals rules created**
![Golden Signals rules](screenshots/13-golden-alert-rules-created.png)

This step is important because dashboards help with investigation, but alerts help with response.

---

## 8. Integrate Slack for alert delivery

**Goal:** Make sure alerts reach people, not just dashboards.

I wired Alertmanager to Slack so incidents could be surfaced in real time where teams already communicate.

**Screenshot — Alertmanager Slack configuration applied**
![Alertmanager Slack config](screenshots/14-alertmanager-slack-config.png)

**Screenshot — Slack alert received successfully**
![Slack alert proof](screenshots/15-slack-alert-message.png)

This proves the monitoring setup can move from detection to notification without manual effort.

---

## 9. Simulate load and pressure to validate the setup under stress

**Goal:** Prove the monitoring and alerting system works during realistic operational conditions.

I generated traffic and resource pressure to trigger visible changes in dashboards and alerts. This allowed me to test whether the system behaved the way I would expect during a real incident.

**Screenshot — Dashboard showing CPU pressure**
![Dasborad CPU pressure](screenshots/16-dasborad-CPU-pressure.png)

**Screenshot — Alert firing in monitoring tools**
![Alert firing](screenshots/17-alert-firing.png)

This final validation step shows the project is not theoretical. It is tested under operational stress.

---

## Business Impact

This project demonstrates strong operational readiness, not just tool installation.

What this setup improves:

* **Earlier issue detection** before users begin reporting failures
* **Faster root-cause identification** using dashboards built around latency, traffic, errors, and saturation
* **Reduced incident response time** because alerts are routed directly to Slack
* **Better production visibility** across both the Kubernetes cluster and the application
* **Improved reliability** by catching resource pressure and error spikes before they become outages
* **Stronger engineering maturity** through proactive monitoring instead of reactive troubleshooting



---

## Troubleshooting

### ServiceMonitor was not recognized

If ServiceMonitor is not available, the monitoring stack was likely not installed first. Since ServiceMonitor depends on CRDs, the stack must be deployed before application monitoring resources.

### Prometheus was not scraping the application

If the target did not appear in Prometheus, common causes included:

* ServiceMonitor labels not matching the Helm release
* Metrics endpoint not exposed correctly
* Service selector mismatch
* Wrong service port mapping

### Targets appeared but stayed DOWN

If a target was discovered but not healthy, I checked:

* whether the `/metrics` endpoint was reachable
* whether endpoints were correctly attached to the service
* whether labels and ports matched between service and ServiceMonitor

### Slack alerts did not arrive

If alerts were visible internally but not delivered to Slack, I verified:

* the Slack secret existed correctly
* Alertmanager was reading the configuration
* the webhook was valid
* Alertmanager logs did not show delivery errors

### Alerts were not firing during testing

If load or pressure did not create alerts, I checked:

* whether the rule thresholds were realistic
* whether the metrics existed in Prometheus
* whether evaluation windows were too long
* whether the test traffic or CPU pressure was strong enough to cross thresholds

---

## Useful CLI

These are the most useful commands I used to validate and troubleshoot the project.

### Check monitoring components

```bash
kubectl get pods -n monitoring
kubectl get svc -n monitoring
kubectl get prometheusrules -n monitoring
```

### Confirm ServiceMonitor support exists

```bash
kubectl get crd | grep servicemonitors
kubectl api-resources | grep -i servicemonitor
```

### Check application resources

```bash
kubectl get pods -n demo
kubectl get svc -n demo
kubectl get servicemonitor -n demo
kubectl get endpoints -n demo demo-metrics-app
```

### Inspect ServiceMonitor details

```bash
kubectl describe servicemonitor -n demo demo-metrics-app
```

### Check application metrics manually

```bash
kubectl port-forward -n demo svc/demo-metrics-app 8080:80
curl -s http://localhost:8080/metrics | head
```

### Access Prometheus

```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090
```

### Access Grafana

```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
kubectl get secret -n monitoring monitoring-grafana -o jsonpath="{.data.admin-password}" | base64 --decode
echo
```

### Check Alertmanager logs

```bash
ALERT_POD=$(kubectl get pods -n monitoring -o name | grep alertmanager | head -n 1 | cut -d/ -f2)
kubectl logs -n monitoring "$ALERT_POD" --tail=200
```

### Send a manual test alert

```bash
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-stack-alertmanager 9093:9093
```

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
        "summary": "Slack alert test from monitoring project",
        "description": "Manual Alertmanager test to confirm Slack delivery."
      },
      "startsAt": "'"$(date -Iseconds)"'"
    }
  ]' \
  http://localhost:9093/api/v2/alerts
```

### Create CPU pressure for testing

```bash
kubectl run cpu-burn --image=busybox -n demo --restart=Never -- sh -c "while true; do :; done"
```

### Remove test CPU pressure

```bash
kubectl delete pod cpu-burn -n demo
```

---

## Cleanup

When testing was complete, I cleaned up the environment by removing the test workload and monitoring resources.

```bash
kubectl delete pod cpu-burn -n demo --ignore-not-found
kubectl delete -f demo-app/ -n demo
helm uninstall monitoring -n monitoring
kubectl delete namespace demo --ignore-not-found
kubectl delete namespace monitoring --ignore-not-found
```

This keeps the cluster clean and prevents leftover monitoring components from consuming resources after testing is done.

