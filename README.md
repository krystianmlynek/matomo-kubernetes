# Readme
* Matomo - Helm chart

Helm chart for running the matomo containers (php) and nginx containers + cronjobs and configmaps needed.

## Professional support

We try to provide general community support in the issue queue, but for professional support, please contact matomo@digitalist.com.

## Version 11, breaking changes and improvements.
* images are not using registry secret by default, you need to set it if you want to use it. This is an improvement, as before you were forced to have a
secret, even if you just public matomo images.
* You don't need to create a secret for matomo license anymore (even not an empty one). If you do have plugins under premium license, you need to add it though.
* tracker.phpfpm values has moved to the proper place: matomo.tracker.phpfpm
* `.Values.nginxWorkerProcesses` has moved to dashboard and tracker deployments values:
`.Values.matomo.dashboard.nginx.nginxWorkerProcesses` and `.Values.matomo.tracker.nginx.nginxWorkerProcesses`. Default is set to '5'.
* Matomo init container is now a template.
* Post install job added. Activated with adding task to `postInstallCommand`, like: `postInstallCommand: php ./console site:add --name="Example" --urls="https://example.org"`
* NOTES.txt added to give some information after install and upgrade.
* Change cause removed as part of the chart.

### Version 12.0.0 (major chart refactor)
* **Services:** `loadbalancer` removed; use `matomo.dashboard.service` and `matomo.tracker.service` (type, port, targetPort, sessionAffinity, etc.). Dedicated service resources: dashboard, tracker, CLI, and metrics.
* **Ingress:** Configuration is per-resource only (`matomo.dashboard.ingress`, `matomo.tracker.ingress`). Global `matomo.ingress.enabled` removed; use each ingress's `enabled` and related fields.
* **Persistence:** New PV/PVC templates; optional hostPath-backed PV. `matomo.persistence` includes hostPath, accessModes, reclaimPolicy. For multiple pods, use ReadWriteMany or schedule all Matomo pods on the same node (e.g. global nodeSelector).
* **Scheduling:** `nodeSelector` and `tolerations` are global defaults; per-resource values (e.g. `matomo.dashboard.nodeSelector`) override when set.
* **Security and init:** `matomo.securityContext`, `nginx.securityContext`, and `matomo.initResources` (and init imagePullPolicy) are configurable.
* **Prometheus:** Optional ServiceMonitors for dashboard/tracker FPM metrics; enable and set `additionalLabels` (e.g. `release: kube-prometheus-stack`) for Prometheus Operator discovery.
* **PHP / nginx:** PHP and PHP-FPM use full config blocks; nginx listen port is driven by `service.targetPort`.

## Dependencies

You need MySQL or MariaDB running, in the cluster our outside, also we recommend to use Redis for Queuedtracking and caching.

We publish [Matomo images on docker hub](https://hub.docker.com/r/digitalist/matomo/tags) - that could be used in this chart - you can also use your own docker images.

## Install

We recommend to use the OCI registry, [hosted at docker hub](https://hub.docker.com/r/digitalist/matomo/).

### OCI

```sh
oci://registry-1.docker.io/digitalist/matomo
```

Download values so you can override it with your own changes.

```sh
helm show values oci://registry-1.docker.io/digitalist/matomo > overrides.yaml

```

Add your overrides add deploy Matomo:

```sh
helm upgrade -i --namespace=mynamespace -f overrides.yaml -i matomo oci://registry-1.docker.io/digitalist/matomo
```

Download values so you can override it with your own changes.

```
helm show values matomo-kubernetes/matomo > overrides.yaml
```

Add your overrides add deploy Matomo:

```
helm upgrade --namespace=mynamespace -f overrides.yaml -i my-matomo matomo-kubernetes/matomo
```


## Matomo - File structure (`charts/matomo` directory)

| File | Description |
| ---- | ----------- |
| `Chart.yaml` | Chart name, version, and metadata. |
| `values.yaml` | Default values; override with `-f` or `--set`. |
| `templates/_helpers.tpl` | Shared template helpers (labels, images, security, init). |
| `templates/persistent-volume-matomo.yaml` | PersistentVolume (when persistence.hostPath is set). |
| `templates/persistent-volume-claim-matomo.yaml` | PersistentVolumeClaim for Matomo data. |
| `templates/service-matomo-dashboard.yaml` | Service for the dashboard. |
| `templates/service-matomo-tracker.yaml` | Service for the tracker. |
| `templates/service-matomo-cli.yaml` | Service for the CLI. |
| `templates/service-matomo-dashboard-metrics.yaml` | Service exposing dashboard FPM metrics. |
| `templates/service-matomo-tracker-metrics.yaml` | Service exposing tracker FPM metrics. |
| `templates/servicemonitor-matomo-dashboard-metrics.yaml` | Prometheus ServiceMonitor for dashboard FPM metrics. |
| `templates/servicemonitor-matomo-tracker-metrics.yaml` | Prometheus ServiceMonitor for tracker FPM metrics. |
| `templates/configmap-matomo.yaml` | Matomo configuration (plugins, install options) in JSON format. |
| `templates/configmap-matomo-cronjob-php.yaml` | PHP ini for coreArchive cronjob. |
| `templates/configmap-matomo-dashboard-php.yaml` | PHP ini for the dashboard. |
| `templates/configmap-matomo-phpfpm.yaml` | PHP-FPM pool config (dashboard / coreArchive). |
| `templates/configmap-matomo-phpfpm-tracker.yaml` | PHP-FPM pool config for the tracker. |
| `templates/configmap-matomo-scheduledtasks-php.yaml` | PHP ini for scheduled-tasks cronjob. |
| `templates/configmap-nginx-matomo-dashboard.yaml` | Nginx config for the dashboard. |
| `templates/configmap-nginx-matomo-tracker.yaml` | Nginx config for the tracker. |
| `templates/configmap-supervisor-tracker.yaml` | Supervisor config for the tracker. |
| `templates/configmap-supervisor-queuedtrackingprocess.yaml` | Supervisor config for queued tracking process. |
| `templates/configmap-supervisor-queuedtrackingmonitor.yaml` | Supervisor config for queued tracking monitor. |
| `templates/cronjob-matomo-corearchive.yaml` | CronJob for core:archive (visitor reports). |
| `templates/cronjob-matomo-scheduled-tasks.yaml` | CronJob for scheduled tasks (e.g. email reports). |
| `templates/deployment-matomo-dashboard.yaml` | Deployment for the dashboard pods. |
| `templates/deployment-matomo-tracker.yaml` | Deployment for the tracker pods. |
| `templates/deployment-matomo-cli.yaml` | Deployment for the CLI pod. |
| `templates/deployment-matomo-queuedtrackingprocess.yaml` | Deployment for queued tracking process. |
| `templates/deployment-matomo-queuedtrackingmonitor.yaml` | Deployment for queued tracking monitor. |
| `templates/ingress-matomo-dashboard.yaml` | Ingress for the dashboard. |
| `templates/ingress-matomo-tracker.yaml` | Ingress for the tracker. |
| `templates/post-install-job.yaml` | Post-install Job (e.g. site:add). |
| `templates/pre-upgrade-job.yaml` | Pre-upgrade Job. |
| `templates/configmaps-extras.yaml` | Extra ConfigMaps (optional). |
| `templates/secrets-extra.yaml` | Extra secrets (optional). |
| `templates/services-extra.yaml` | Extra services (optional). |
| `templates/configmap-pre-upgrade-extras.yaml` | Extra pre-upgrade ConfigMap (optional). |

## Matomo configuration

Default values and types are in [charts/matomo/values.yaml](charts/matomo/values.yaml). The [chart README](charts/matomo/README.md) has a Configuration overview and a full auto-generated Values table.

### All value blocks and keys

| Block / key | Sub-keys / description |
| ----------- | ---------------------- |
| `namespace` | Namespace to deploy into (string). |
| `global` | `imageRegistry`, `imagePullSecrets`, `imagePullPolicy`. |
| `matomo` | Top-level Matomo settings (see below). |
| `matomo.image`, `matomo.imageRegistry`, `matomo.imagePullPolicy`, `matomo.imagePullSecrets` | Image and pull settings (overridable by global). |
| `matomo.runAsUser` | Run Matomo/PHP-FPM containers as this user ID. |
| `matomo.securityContext` | Container securityContext (override defaults when set). |
| `matomo.installCommand` | Init container install command. |
| `matomo.initResources` | Init container `limits` and `requests`. |
| `matomo.postInstallSleepTime`, `matomo.postInstallCommand`, `matomo.preUpgradeSleepTime`, `matomo.preUpgradeCommand` | Post-install and pre-upgrade hooks. |
| `matomo.extralabels`, `matomo.extraAnnotations`, `matomo.podLabels`, `matomo.podAnnotations` | Labels and annotations for resources/pods. |
| `matomo.phpfpm.config` | PHP-FPM pool config (multiline string; shared by dashboard and coreArchive). |
| `matomo.persistence` | `enabled`, `storageClass`, `accessModes`, `size`, `dataSource`, `existingClaim`, `hostPath`, `hostPathType`, `reclaimPolicy`, `annotations`, `selector`. Use ReadWriteMany for multiple pods or pin to one node. |
| `matomo.env` | List of env vars to inject. |
| `matomo.license` | `secretKeyRef` for premium license. |
| `matomo.cli` | `enabled`, `replicas`, `podLabels`, `podAnnotations`, `nodeSelector`, `tolerations`, `resources`. |
| `matomo.cronJobs.coreArchive` | `enabled`, `podLabels`, `podAnnotations`, `nodeSelector`, `tolerations`, `schedule`, `concurrencyPolicy`, `activeDeadlineSeconds`, `command`, `resources`, `php.config`. |
| `matomo.cronJobs.scheduledTasks` | Same structure as coreArchive; `php.config` often has higher memory. |
| `matomo.dashboard` | `enabled`, `replicas`, `podLabels`, `podAnnotations`, `nodeSelector`, `tolerations`, `php.config`, `fpmMetrics`, `ingress`, `service`, `firstuser`, `nginx`, `sidecars`. |
| `matomo.dashboard.fpmMetrics` | `enabled`, `imageRegistry`, `image`, `imagePullPolicy`, `port`, `securityContext`, `resources`, `serviceMonitor` (see below). |
| `matomo.dashboard.fpmMetrics.serviceMonitor` | `enabled`, `additionalLabels`, `interval`, `scrapeTimeout`, `honorLabels`, `relabelings`, `metricRelabelings`. Set `additionalLabels` (e.g. `release: kube-prometheus-stack`) for Prometheus Operator. |
| `matomo.dashboard.ingress` | `enabled`, `hostname`, `tls`, `secretName`, `ingressClassName`, `path`, `pathType`, `extraPaths`, `extraLabels`, `annotations`, `whitelist`. |
| `matomo.dashboard.service` | `type`, `port`, `targetPort`, `protocol`, `nodePort`, `sessionAffinity`, `sessionAffinityConfig`, `annotations`, `externalTrafficPolicy`, `loadBalancerIP`, `loadBalancerSourceRanges`, `clusterIP`. |
| `matomo.dashboard.firstuser` | `username`, `password`, `email`. |
| `matomo.dashboard.nginx` | `nginxWorkerProcesses`, `imageRegistry`, `image`, `imagePullPolicy`, `conf`, `livenessProbe`, `readinessProbe`, `resources`. |
| `matomo.queuedTrackingMonitor` | `enabled`, `podLabels`, `podAnnotations`, `nodeSelector`, `tolerations`, `resources`. |
| `matomo.queuedTrackingProcess` | `enabled`, `replicas`, `podLabels`, `podAnnotations`, `nodeSelector`, `tolerations`, `resources`. |
| `matomo.tracker` | `enabled`, `replicas`, `podLabels`, `podAnnotations`, `nodeSelector`, `tolerations`, `ingress`, `service`, `fpmMetrics`, `nginx`, `phpfpm.config`. |
| `matomo.tracker.ingress` | Same shape as `matomo.dashboard.ingress` (no `path`; uses pathType for tracking paths). |
| `matomo.tracker.service` | Same shape as `matomo.dashboard.service`. |
| `matomo.tracker.fpmMetrics` | Same shape as `matomo.dashboard.fpmMetrics`. |
| `matomo.tracker.nginx` | Same shape as `matomo.dashboard.nginx`. |
| `matomo.tracker.phpfpm.config` | PHP-FPM pool config for tracker (optional; falls back to `matomo.phpfpm.config`). |
| `nginx` | Global nginx defaults: `imageRegistry`, `image`, `imagePullPolicy`, `imagePullSecrets`, `runAsUser`, `securityContext`. Overridable by `matomo.dashboard.nginx.*` and `matomo.tracker.nginx.*`. |
| `db` | `hostname`, `password.secretKeyRef` (`name`, `key`), `name`, `username`, `prefix`. |
| `extraSecrets` | `create`, `data`. |
| `extraServices` | List of extra Service definitions. |
| `extraConfigMaps` | `create`, `data`. |
| `extraVolumes` | List of extra volumes. |
| `extraVolumeMounts` | List of extra volumeMounts. |
| `nodeSelector` | Default node selector (used when per-resource `nodeSelector` is empty). |
| `tolerations` | Default tolerations (used when per-resource `tolerations` is empty). |
