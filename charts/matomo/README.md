# matomo

![Version: 12.0.0](https://img.shields.io/badge/Version-12.0.0-informational?style=flat-square) ![AppVersion: 5.7.1](https://img.shields.io/badge/AppVersion-5.7.1-informational?style=flat-square)

A Helm chart for Matomo

## Configuration overview

- **Persistence:** PV/PVC and optional hostPath; `matomo.persistence` (enabled, hostPath, accessModes, size, reclaimPolicy). For multiple pods use ReadWriteMany or pin all pods to one node (e.g. nodeSelector).
- **Services:** Per-resource service blocks; `matomo.dashboard.service`, `matomo.tracker.service` (type, port, targetPort, protocol). Dedicated service templates; no loadbalancer templates.
- **Ingress:** Per-resource only; `matomo.dashboard.ingress`, `matomo.tracker.ingress` (enabled, hostname, tls, path, extraPaths, annotations, extraLabels). No global ingress switch.
- **Images:** Hierarchy: `global.imageRegistry` / `global.imagePullPolicy`, then `matomo.*` / `nginx.*`, then per-component overrides (e.g. `matomo.dashboard.nginx.image`).
- **Security:** `matomo.securityContext`, `nginx.securityContext`, `matomo.initResources`; per-container overrides where applicable.
- **Scheduling:** `nodeSelector` and `tolerations` as global defaults; per-resource overrides (e.g. `matomo.dashboard.nodeSelector`) take precedence when set.
- **PHP / PHP-FPM:** Full config blocks: `matomo.phpfpm.config`, `matomo.dashboard.php.config`, `matomo.tracker.phpfpm.config`, cronjob PHP configs; ConfigMaps created only when the corresponding component is enabled.
- **Prometheus:** FPM metrics and ServiceMonitors; `matomo.dashboard.fpmMetrics.serviceMonitor.enabled`, `matomo.tracker.fpmMetrics.serviceMonitor.enabled`; set `additionalLabels` (e.g. `release: kube-prometheus-stack`) so Prometheus Operator discovers them.

## Values

Values table generated with [helm-docs](https://github.com/norwoodj/helm-docs).

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| db.hostname | string | `"matomo-db-mysql"` |  |
| db.name | string | `"matomo"` |  |
| db.password.secretKeyRef.key | string | `"mysql-root-password"` |  |
| db.password.secretKeyRef.name | string | `"matomo-db-mysql"` |  |
| db.prefix | string | `"matomo_"` |  |
| db.username | string | `"root"` |  |
| extraConfigMaps | object | `{"create":false,"data":{}}` | Extra configMaps |
| extraSecrets | object | `{"create":false,"data":{}}` | Extra secrets |
| extraServices | object | `{}` | Extra services |
| extraVolumeMounts | list | `[]` | Extra volumes to mount |
| extraVolumes | list | `[]` | Extra volumes |
| global | object | `{"imagePullPolicy":"Always","imagePullSecrets":[],"imageRegistry":""}` | Global settings |
| global.imagePullPolicy | string | `"Always"` | Global image pull policy (can be overridden per component). Options: Always, IfNotPresent, Never |
| global.imagePullSecrets | list | `[]` | Global image pull secrets |
| global.imageRegistry | string | `""` | Global image registry. If set, this registry will be prepended to all image names. Example: "registry.example.com" transforms "matomo:5.2.1" to "registry.example.com/matomo:5.2.1" |
| matomo.cli.enabled | bool | `true` |  |
| matomo.cli.nodeSelector | object | `{}` | Node selector for CLI pods (overrides global nodeSelector) |
| matomo.cli.podAnnotations | object | `{}` | Pod-level annotations for CLI pods |
| matomo.cli.podLabels | object | `{}` | Pod-level labels for CLI pods |
| matomo.cli.replicas | int | `1` |  |
| matomo.cli.resources | object | `{}` |  |
| matomo.cli.tolerations | list | `[]` | Tolerations for CLI pods (overrides global tolerations) |
| matomo.cronJobs.coreArchive.activeDeadlineSeconds | int | `43200` |  |
| matomo.cronJobs.coreArchive.command | string | `"./console core:archive --disable-scheduled-tasks"` |  |
| matomo.cronJobs.coreArchive.concurrencyPolicy | string | `"Allow"` |  |
| matomo.cronJobs.coreArchive.enabled | bool | `true` |  |
| matomo.cronJobs.coreArchive.nodeSelector | object | `{}` | Node selector for coreArchive CronJob pods (overrides global nodeSelector) |
| matomo.cronJobs.coreArchive.php | object | `{"config":"expose_php=Off\nopcache.memory_consumption=512\nopcache.interned_strings_buffer=16\nopcache.save_comments=1\nopcache.jit_buffer_size=256M\nopcache.jit=1235\nmax_execution_time=0\npost_max_size=1500M\nupload_max_filesize=32M\nmax_input_time=1800\nmax_file_uploads=300\nmemory_limit=2G\ndisplay_errors=Off\nerror_reporting=22527\nmysqli.reconnect=On\nmysqli.allow_local_infile=On\ndefault_socket_timeout=20\nmax_input_vars=2000\n"}` | PHP ini configuration (zz-global.ini) for coreArchive cronjob Modify or extend as needed |
| matomo.cronJobs.coreArchive.podAnnotations | object | `{}` | Pod-level annotations for coreArchive CronJob pods |
| matomo.cronJobs.coreArchive.podLabels | object | `{}` | Pod-level labels for coreArchive CronJob pods |
| matomo.cronJobs.coreArchive.resources | object | `{}` |  |
| matomo.cronJobs.coreArchive.schedule | string | `"*/60 * * * *"` |  |
| matomo.cronJobs.coreArchive.tolerations | list | `[]` | Tolerations for coreArchive CronJob pods (overrides global tolerations) |
| matomo.cronJobs.scheduledTasks.activeDeadlineSeconds | int | `43200` |  |
| matomo.cronJobs.scheduledTasks.command | string | `"./console scheduled-tasks:run"` |  |
| matomo.cronJobs.scheduledTasks.enabled | bool | `true` |  |
| matomo.cronJobs.scheduledTasks.nodeSelector | object | `{}` | Node selector for scheduledTasks CronJob pods (overrides global nodeSelector) |
| matomo.cronJobs.scheduledTasks.php | object | `{"config":"expose_php=Off\nopcache.memory_consumption=512\nopcache.interned_strings_buffer=16\nopcache.save_comments=1\nopcache.jit_buffer_size=256M\nopcache.jit=1235\nmax_execution_time=0\npost_max_size=1500M\nupload_max_filesize=32M\nmax_input_time=1800\nmax_file_uploads=300\nmemory_limit=4G\ndisplay_errors=Off\nerror_reporting=22527\nmysqli.reconnect=On\nmysqli.allow_local_infile=On\ndefault_socket_timeout=20\nmax_input_vars=2000\n"}` | PHP ini configuration (zz-global.ini) for scheduledTasks cronjob Modify or extend as needed (typically needs higher memory than other cronjobs) |
| matomo.cronJobs.scheduledTasks.podAnnotations | object | `{}` | Pod-level annotations for scheduledTasks CronJob pods |
| matomo.cronJobs.scheduledTasks.podLabels | object | `{}` | Pod-level labels for scheduledTasks CronJob pods |
| matomo.cronJobs.scheduledTasks.resources | object | `{}` |  |
| matomo.cronJobs.scheduledTasks.schedule | string | `"*/60 * * * *"` |  |
| matomo.cronJobs.scheduledTasks.tolerations | list | `[]` | Tolerations for scheduledTasks CronJob pods (overrides global tolerations) |
| matomo.dashboard.enabled | bool | `true` |  |
| matomo.dashboard.firstuser | object | `{"email":"foo@example.com","password":"admin123","username":"admin"}` | Initial admin user configuration |
| matomo.dashboard.fpmMetrics | object | `{"enabled":true,"image":"hipages/php-fpm_exporter:2.2.0","imagePullPolicy":"","imageRegistry":"","port":9253,"resources":{"limits":{"memory":"128Mi"},"requests":{"cpu":"15m","memory":"32Mi"}},"securityContext":{},"serviceMonitor":{"additionalLabels":{},"enabled":false,"honorLabels":false,"interval":"30s","metricRelabelings":[],"relabelings":[],"scrapeTimeout":"10s"}}` | FPM metrics exporter configuration |
| matomo.dashboard.fpmMetrics.imagePullPolicy | string | `""` | Image pull policy for dashboard FPM metrics (overrides matomo.imagePullPolicy and global.imagePullPolicy) |
| matomo.dashboard.fpmMetrics.imageRegistry | string | `""` | FPM metrics exporter image registry (overrides global.imageRegistry) |
| matomo.dashboard.fpmMetrics.port | int | `9253` | Port for FPM metrics exporter |
| matomo.dashboard.fpmMetrics.securityContext | object | `{}` | Container securityContext for FPM metrics sidecar (overrides defaults when set) |
| matomo.dashboard.fpmMetrics.serviceMonitor | object | `{"additionalLabels":{},"enabled":false,"honorLabels":false,"interval":"30s","metricRelabelings":[],"relabelings":[],"scrapeTimeout":"10s"}` | ServiceMonitor configuration for Prometheus Operator |
| matomo.dashboard.fpmMetrics.serviceMonitor.additionalLabels | object | `{}` | Additional labels for ServiceMonitor (e.g., release: prometheus) |
| matomo.dashboard.fpmMetrics.serviceMonitor.enabled | bool | `false` | Enable ServiceMonitor creation |
| matomo.dashboard.fpmMetrics.serviceMonitor.honorLabels | bool | `false` | HonorLabels chooses the metric's labels on collisions with target labels |
| matomo.dashboard.fpmMetrics.serviceMonitor.interval | string | `"30s"` | Scrape interval |
| matomo.dashboard.fpmMetrics.serviceMonitor.metricRelabelings | list | `[]` | Metric relabeling configs |
| matomo.dashboard.fpmMetrics.serviceMonitor.relabelings | list | `[]` | Additional relabeling configs |
| matomo.dashboard.fpmMetrics.serviceMonitor.scrapeTimeout | string | `"10s"` | Scrape timeout |
| matomo.dashboard.ingress | object | `{"annotations":{"digitalist.cloud/instance":"matomo","nginx.ingress.kubernetes.io/enable-cors":"true","nginx.ingress.kubernetes.io/proxy-body-size":"200m","nginx.ingress.kubernetes.io/proxy-read-timeout":"700","nginx.ingress.kubernetes.io/use-regex":"true"},"enabled":true,"extraLabels":{},"extraPaths":[],"hostname":"my.host","ingressClassName":"","path":"/","pathType":"ImplementationSpecific","secretName":"","tls":false,"whitelist":""}` | Ingress configuration for dashboard |
| matomo.dashboard.ingress.annotations | object | `{"digitalist.cloud/instance":"matomo","nginx.ingress.kubernetes.io/enable-cors":"true","nginx.ingress.kubernetes.io/proxy-body-size":"200m","nginx.ingress.kubernetes.io/proxy-read-timeout":"700","nginx.ingress.kubernetes.io/use-regex":"true"}` | Dashboard-specific ingress annotations |
| matomo.dashboard.ingress.enabled | bool | `true` | Enable Ingress for dashboard (only applies when dashboard.enabled is true) |
| matomo.dashboard.ingress.extraLabels | object | `{}` | Extra labels for dashboard Ingress resource metadata |
| matomo.dashboard.ingress.extraPaths | list | `[]` | Extra paths to prepend to dashboard ingress (useful for additional backends) |
| matomo.dashboard.ingress.hostname | string | `"my.host"` | Hostname for dashboard ingress |
| matomo.dashboard.ingress.ingressClassName | string | `""` | Ingress class name for dashboard |
| matomo.dashboard.ingress.path | string | `"/"` | Path for dashboard ingress |
| matomo.dashboard.ingress.pathType | string | `"ImplementationSpecific"` | Path type for dashboard ingress |
| matomo.dashboard.ingress.secretName | string | `""` | TLS secret name for dashboard ingress |
| matomo.dashboard.ingress.tls | bool | `false` | Enable TLS for dashboard ingress |
| matomo.dashboard.ingress.whitelist | string | `""` | IP whitelist for dashboard ingress (CIDR notation) |
| matomo.dashboard.nginx.conf | string | `""` |  |
| matomo.dashboard.nginx.image | string | `""` | Dashboard-specific nginx image (leave empty to use global nginx.image) |
| matomo.dashboard.nginx.imagePullPolicy | string | `""` | Image pull policy for dashboard nginx (overrides nginx.imagePullPolicy and global.imagePullPolicy) |
| matomo.dashboard.nginx.imageRegistry | string | `""` | Dashboard-specific nginx image registry (overrides nginx.imageRegistry and global.imageRegistry) |
| matomo.dashboard.nginx.livenessProbe.exec.command[0] | string | `"/bin/sh"` |  |
| matomo.dashboard.nginx.livenessProbe.exec.command[1] | string | `"-c"` |  |
| matomo.dashboard.nginx.livenessProbe.exec.command[2] | string | `"[ -f /tmp/nginx.pid ] && ps -A | grep nginx"` |  |
| matomo.dashboard.nginx.livenessProbe.initialDelaySeconds | int | `10` |  |
| matomo.dashboard.nginx.livenessProbe.periodSeconds | int | `5` |  |
| matomo.dashboard.nginx.nginxWorkerProcesses | int | `5` |  |
| matomo.dashboard.nginx.readinessProbe.httpGet.path | string | `"/index.php"` |  |
| matomo.dashboard.nginx.readinessProbe.httpGet.port | int | `8080` |  |
| matomo.dashboard.nginx.readinessProbe.httpGet.scheme | string | `"HTTP"` |  |
| matomo.dashboard.nginx.readinessProbe.initialDelaySeconds | int | `10` |  |
| matomo.dashboard.nginx.readinessProbe.periodSeconds | int | `5` |  |
| matomo.dashboard.nodeSelector | object | `{}` | Node selector for dashboard pods (overrides global nodeSelector) |
| matomo.dashboard.php | object | `{"config":"expose_php=Off\nopcache.memory_consumption=512\nopcache.interned_strings_buffer=16\nopcache.save_comments=1\nopcache.jit_buffer_size=256M\nopcache.jit=1235\nmax_execution_time=300\npost_max_size=1500M\nupload_max_filesize=32M\nmax_input_time=3600\nmax_file_uploads=300\nmemory_limit=2G\ndisplay_errors=Off\nerror_reporting=22527\nmysqli.reconnect=On\nmysqli.allow_local_infile=On\ndefault_socket_timeout=20\nmax_input_vars=2000\n"}` | PHP ini configuration (zz-global.ini) for dashboard Modify or extend as needed |
| matomo.dashboard.podAnnotations | object | `{}` | Pod-level annotations for dashboard pods |
| matomo.dashboard.podLabels | object | `{}` | Pod-level labels for dashboard pods |
| matomo.dashboard.replicas | int | `1` |  |
| matomo.dashboard.service | object | `{"annotations":{},"clusterIP":"","externalTrafficPolicy":"","loadBalancerIP":"","loadBalancerSourceRanges":[],"nodePort":"","port":8080,"protocol":"TCP","sessionAffinity":"None","sessionAffinityConfig":{},"targetPort":8080,"type":"ClusterIP"}` | Service configuration for dashboard |
| matomo.dashboard.service.annotations | object | `{}` | Service annotations |
| matomo.dashboard.service.clusterIP | string | `""` | Cluster IP (set to "None" for headless service, leave empty for auto-assignment) |
| matomo.dashboard.service.externalTrafficPolicy | string | `""` | External traffic policy (Cluster, Local) - for LoadBalancer/NodePort |
| matomo.dashboard.service.loadBalancerIP | string | `""` | Load balancer IP (for LoadBalancer type) |
| matomo.dashboard.service.loadBalancerSourceRanges | list | `[]` | Load balancer source ranges (CIDR blocks allowed to access LoadBalancer) |
| matomo.dashboard.service.nodePort | string | `""` | Node port (only for NodePort/LoadBalancer type, leave empty for auto-assignment) |
| matomo.dashboard.service.port | int | `8080` | Service port |
| matomo.dashboard.service.protocol | string | `"TCP"` | Service protocol |
| matomo.dashboard.service.sessionAffinity | string | `"None"` | Session affinity (None, ClientIP) |
| matomo.dashboard.service.sessionAffinityConfig | object | `{}` | Session affinity config (e.g., ClientIP timeout) |
| matomo.dashboard.service.targetPort | int | `8080` | Service target port (container port) |
| matomo.dashboard.service.type | string | `"ClusterIP"` | Service type (ClusterIP, NodePort, LoadBalancer) |
| matomo.dashboard.sidecars | list | `[]` |  |
| matomo.dashboard.tolerations | list | `[]` | Tolerations for dashboard pods (overrides global tolerations) |
| matomo.env | list | `[]` | Env variables to inject, if any. |
| matomo.extraAnnotations | object | `{}` | Common annotations to add to all Matomo resources metadata |
| matomo.extralabels | object | `{}` | Common labels to add to all Matomo resources (Deployments, Services, ConfigMaps, Ingress, etc.) |
| matomo.image | string | `"digitalist/matomo:5.7.1"` | Which image to use for Matomo deployment. Can be "imageName:tag" or "registry/imageName:tag" If imageRegistry or global.imageRegistry is set, it will be prepended automatically |
| matomo.imagePullPolicy | string | `""` | Image pull policy for Matomo containers (overrides global.imagePullPolicy) |
| matomo.imagePullSecrets | list | `[]` | Image pull secrets for Matomo. |
| matomo.imageRegistry | string | `""` | Image registry to use for all Matomo components (overrides global.imageRegistry if set). Example: "myregistry.azurecr.io" transforms "matomo:5.2.1" to "myregistry.azurecr.io/matomo:5.2.1" |
| matomo.initResources | object | `{"limits":{"cpu":"200m","memory":"512Mi"},"requests":{"cpu":"100m","memory":"128Mi"}}` | Resources for the init container that syncs Matomo files and runs installation |
| matomo.installCommand | string | `"./console plugin:activate ExtraTools && ./console matomo:install --install-file=/tmp/matomo/install.json --force --do-not-drop-db"` | Install command. If already installed, it just creates the needed config. |
| matomo.license | string | `nil` |  |
| matomo.livenessProbe | object | `{}` |  |
| matomo.persistence.accessModes | list | `["ReadWriteOnce"]` | PVC Access Modes |
| matomo.persistence.annotations | object | `{}` | Annotations to add to the PVC |
| matomo.persistence.dataSource | object | `{}` | Custom PVC data source |
| matomo.persistence.enabled | bool | `true` | Enable persistence using PVC. If false, uses emptyDir (data lost on pod restart) |
| matomo.persistence.existingClaim | string | `""` | Use existing PVC instead of creating new one. If set, size/storageClass are ignored |
| matomo.persistence.hostPath | string | `""` | Use hostPath instead of PVC |
| matomo.persistence.hostPathType | string | `"DirectoryOrCreate"` | hostPath type (DirectoryOrCreate, Directory, FileOrCreate, File, Socket, CharDevice, BlockDevice) |
| matomo.persistence.reclaimPolicy | string | `"Retain"` | PV reclaim policy (Retain, Delete) - only used when hostPath is set |
| matomo.persistence.selector | object | `{}` | Selector to match existing PV. If set, PVC won't dynamically provision |
| matomo.persistence.size | string | `"1Gi"` | PVC Storage Request size |
| matomo.persistence.storageClass | string | `""` | PVC Storage Class. If empty, uses cluster default. |
| matomo.phpfpm | object | `{"config":"[www]\npm = ondemand\npm.max_children = 100\npm.start_servers = 5\npm.min_spare_servers = 5\npm.max_spare_servers = 75\npm.max_requests = 500\npm.process_idle_timeout = 480s\nphp_admin_value[memory_limit] = 2048M\npm.status_path = /status\n"}` | PHP-FPM pool configuration (zz-global.conf) shared by dashboard and coreArchive cronjob Modify or extend as needed |
| matomo.podAnnotations | object | `{}` | Pod-level annotations to add to all Matomo pod templates |
| matomo.podLabels | object | `{}` | Pod-level labels to add to all Matomo pod templates |
| matomo.postInstallCommand | string | `""` |  |
| matomo.postInstallSleepTime | int | `5` |  |
| matomo.preUpgradeCommand | string | `""` |  |
| matomo.preUpgradeSleepTime | int | `5` |  |
| matomo.queuedTrackingMonitor.enabled | bool | `true` |  |
| matomo.queuedTrackingMonitor.nodeSelector | object | `{}` | Node selector for queuedTrackingMonitor pods (overrides global nodeSelector) |
| matomo.queuedTrackingMonitor.podAnnotations | object | `{}` | Pod-level annotations for queuedTrackingMonitor pods |
| matomo.queuedTrackingMonitor.podLabels | object | `{}` | Pod-level labels for queuedTrackingMonitor pods |
| matomo.queuedTrackingMonitor.resources.limits.cpu | string | `"500m"` |  |
| matomo.queuedTrackingMonitor.resources.limits.memory | string | `"180Mi"` |  |
| matomo.queuedTrackingMonitor.resources.requests.cpu | string | `"300m"` |  |
| matomo.queuedTrackingMonitor.resources.requests.memory | string | `"128Mi"` |  |
| matomo.queuedTrackingMonitor.tolerations | list | `[]` | Tolerations for queuedTrackingMonitor pods (overrides global tolerations) |
| matomo.queuedTrackingProcess.enabled | bool | `true` |  |
| matomo.queuedTrackingProcess.nodeSelector | object | `{}` | Node selector for queuedTrackingProcess pods (overrides global nodeSelector) |
| matomo.queuedTrackingProcess.podAnnotations | object | `{}` | Pod-level annotations for queuedTrackingProcess pods |
| matomo.queuedTrackingProcess.podLabels | object | `{}` | Pod-level labels for queuedTrackingProcess pods |
| matomo.queuedTrackingProcess.replicas | int | `1` |  |
| matomo.queuedTrackingProcess.resources.limits.cpu | string | `"1"` |  |
| matomo.queuedTrackingProcess.resources.limits.memory | string | `"220Mi"` |  |
| matomo.queuedTrackingProcess.resources.requests.cpu | string | `"250m"` |  |
| matomo.queuedTrackingProcess.resources.requests.memory | string | `"128Mi"` |  |
| matomo.queuedTrackingProcess.tolerations | list | `[]` | Tolerations for queuedTrackingProcess pods (overrides global tolerations) |
| matomo.readinessProbe | object | `{}` |  |
| matomo.runAsUser | int | `82` | run container as user id. |
| matomo.securityContext | object | `{}` | Container securityContext for Matomo/PHP-FPM containers (overrides defaults when set) When empty, uses runAsUser above with privileged: false, allowPrivilegeEscalation: false |
| matomo.tracker.enabled | bool | `true` |  |
| matomo.tracker.fpmMetrics | object | `{"enabled":true,"image":"hipages/php-fpm_exporter:2.2.0","imagePullPolicy":"","imageRegistry":"","port":9253,"resources":{"limits":{"cpu":"40m","memory":"32Mi"},"requests":{"cpu":"40m","memory":"32Mi"}},"securityContext":{},"serviceMonitor":{"additionalLabels":{},"enabled":false,"honorLabels":false,"interval":"30s","metricRelabelings":[],"relabelings":[],"scrapeTimeout":"10s"}}` | FPM metrics exporter configuration for tracker |
| matomo.tracker.fpmMetrics.imagePullPolicy | string | `""` | Image pull policy for tracker FPM metrics (overrides matomo.imagePullPolicy and global.imagePullPolicy) |
| matomo.tracker.fpmMetrics.imageRegistry | string | `""` | FPM metrics exporter image registry for tracker (overrides global.imageRegistry) |
| matomo.tracker.fpmMetrics.port | int | `9253` | Port for FPM metrics exporter |
| matomo.tracker.fpmMetrics.securityContext | object | `{}` | Container securityContext for FPM metrics sidecar (overrides defaults when set) |
| matomo.tracker.fpmMetrics.serviceMonitor | object | `{"additionalLabels":{},"enabled":false,"honorLabels":false,"interval":"30s","metricRelabelings":[],"relabelings":[],"scrapeTimeout":"10s"}` | ServiceMonitor configuration for Prometheus Operator |
| matomo.tracker.fpmMetrics.serviceMonitor.additionalLabels | object | `{}` | Additional labels for ServiceMonitor (e.g., release: prometheus) |
| matomo.tracker.fpmMetrics.serviceMonitor.enabled | bool | `false` | Enable ServiceMonitor creation |
| matomo.tracker.fpmMetrics.serviceMonitor.honorLabels | bool | `false` | HonorLabels chooses the metric's labels on collisions with target labels |
| matomo.tracker.fpmMetrics.serviceMonitor.interval | string | `"30s"` | Scrape interval |
| matomo.tracker.fpmMetrics.serviceMonitor.metricRelabelings | list | `[]` | Metric relabeling configs |
| matomo.tracker.fpmMetrics.serviceMonitor.relabelings | list | `[]` | Additional relabeling configs |
| matomo.tracker.fpmMetrics.serviceMonitor.scrapeTimeout | string | `"10s"` | Scrape timeout |
| matomo.tracker.ingress | object | `{"annotations":{"digitalist.cloud/instance":"matomo","nginx.ingress.kubernetes.io/use-regex":"true"},"enabled":true,"extraLabels":{},"extraPaths":[],"hostname":"my.host","ingressClassName":"","pathType":"ImplementationSpecific","secretName":"","tls":false}` | Ingress configuration for tracker |
| matomo.tracker.ingress.annotations | object | `{"digitalist.cloud/instance":"matomo","nginx.ingress.kubernetes.io/use-regex":"true"}` | Tracker-specific ingress annotations |
| matomo.tracker.ingress.enabled | bool | `true` | Enable Ingress for tracker (only applies when tracker.enabled is true) |
| matomo.tracker.ingress.extraLabels | object | `{}` | Extra labels for tracker Ingress resource metadata |
| matomo.tracker.ingress.extraPaths | list | `[]` | Extra paths to prepend to tracker ingress (useful for additional backends) |
| matomo.tracker.ingress.hostname | string | `"my.host"` | Hostname for tracker ingress |
| matomo.tracker.ingress.ingressClassName | string | `""` | Ingress class name for tracker |
| matomo.tracker.ingress.pathType | string | `"ImplementationSpecific"` | Path type for tracker ingress paths |
| matomo.tracker.ingress.secretName | string | `""` | TLS secret name for tracker ingress |
| matomo.tracker.ingress.tls | bool | `false` | Enable TLS for tracker ingress |
| matomo.tracker.nginx.image | string | `""` | Tracker-specific nginx image (leave empty to use global nginx.image) |
| matomo.tracker.nginx.imagePullPolicy | string | `""` | Image pull policy for tracker nginx (overrides nginx.imagePullPolicy and global.imagePullPolicy) |
| matomo.tracker.nginx.imageRegistry | string | `""` | Tracker-specific nginx image registry (overrides nginx.imageRegistry and global.imageRegistry) |
| matomo.tracker.nginx.livenessProbe.exec.command[0] | string | `"/bin/sh"` |  |
| matomo.tracker.nginx.livenessProbe.exec.command[1] | string | `"-c"` |  |
| matomo.tracker.nginx.livenessProbe.exec.command[2] | string | `"[ -f /tmp/nginx.pid ] && ps -A | grep nginx"` |  |
| matomo.tracker.nginx.livenessProbe.initialDelaySeconds | int | `10` |  |
| matomo.tracker.nginx.livenessProbe.periodSeconds | int | `5` |  |
| matomo.tracker.nginx.nginxWorkerProcesses | int | `5` |  |
| matomo.tracker.nginx.readinessProbe.httpGet.path | string | `"/matomo.js"` |  |
| matomo.tracker.nginx.readinessProbe.httpGet.port | int | `8080` |  |
| matomo.tracker.nginx.readinessProbe.httpGet.scheme | string | `"HTTP"` |  |
| matomo.tracker.nginx.readinessProbe.initialDelaySeconds | int | `10` |  |
| matomo.tracker.nginx.readinessProbe.periodSeconds | int | `5` |  |
| matomo.tracker.nginx.resources | string | `nil` |  |
| matomo.tracker.nodeSelector | object | `{}` | Node selector for tracker pods (overrides global nodeSelector) |
| matomo.tracker.phpfpm | object | `{"config":"[www]\npm = ondemand\npm.max_children = 75\npm.start_servers = 5\npm.min_spare_servers = 5\npm.max_spare_servers = 75\npm.max_requests = 500\npm.process_idle_timeout = 600s\nphp_admin_value[memory_limit] = 2048M\npm.status_path = /status\n"}` | PHP-FPM pool configuration (zz-global.conf) for tracker Modify or extend as needed. Leave empty to use global matomo.phpfpm.config |
| matomo.tracker.podAnnotations | object | `{}` | Pod-level annotations for tracker pods |
| matomo.tracker.podLabels | object | `{}` | Pod-level labels for tracker pods |
| matomo.tracker.replicas | int | `1` |  |
| matomo.tracker.service | object | `{"annotations":{},"clusterIP":"","externalTrafficPolicy":"","loadBalancerIP":"","loadBalancerSourceRanges":[],"nodePort":"","port":8080,"protocol":"TCP","sessionAffinity":"None","sessionAffinityConfig":{},"targetPort":8080,"type":"ClusterIP"}` | Service configuration for tracker |
| matomo.tracker.service.annotations | object | `{}` | Service annotations |
| matomo.tracker.service.clusterIP | string | `""` | Cluster IP (set to "None" for headless service, leave empty for auto-assignment) |
| matomo.tracker.service.externalTrafficPolicy | string | `""` | External traffic policy (Cluster, Local) - for LoadBalancer/NodePort |
| matomo.tracker.service.loadBalancerIP | string | `""` | Load balancer IP (for LoadBalancer type) |
| matomo.tracker.service.loadBalancerSourceRanges | list | `[]` | Load balancer source ranges (CIDR blocks allowed to access LoadBalancer) |
| matomo.tracker.service.nodePort | string | `""` | Node port (only for NodePort/LoadBalancer type, leave empty for auto-assignment) |
| matomo.tracker.service.port | int | `8080` | Service port |
| matomo.tracker.service.protocol | string | `"TCP"` | Service protocol |
| matomo.tracker.service.sessionAffinity | string | `"None"` | Session affinity (None, ClientIP) |
| matomo.tracker.service.sessionAffinityConfig | object | `{}` | Session affinity config (e.g., ClientIP timeout) |
| matomo.tracker.service.targetPort | int | `8080` | Service target port (container port) |
| matomo.tracker.service.type | string | `"ClusterIP"` | Service type (ClusterIP, NodePort, LoadBalancer) |
| matomo.tracker.tolerations | list | `[]` | Tolerations for tracker pods (overrides global tolerations) |
| namespace | string | `"matomo"` | Namespace to install Matomo in, default matomo. |
| nginx | object | `{"image":"digitalist/nginx:1.21.6","imagePullPolicy":"","imagePullSecrets":[],"imageRegistry":"","runAsUser":100,"securityContext":{}}` | Global nginx configuration (default for dashboard and tracker) Can be overridden per-component via matomo.dashboard.nginx.* or matomo.tracker.nginx.* |
| nginx.image | string | `"digitalist/nginx:1.21.6"` | Nginx image (name and tag) |
| nginx.imagePullPolicy | string | `""` | Image pull policy for nginx containers (overrides global.imagePullPolicy) |
| nginx.imageRegistry | string | `""` | Nginx image registry (overrides global.imageRegistry if set) |
| nginx.runAsUser | int | `100` | Run nginx container as user id |
| nginx.securityContext | object | `{}` | Container securityContext for Nginx containers (overrides defaults when set) |
| nodeSelector | object | `{}` | Default node labels for pod assignment (used when per-resource nodeSelector is empty) |
| tolerations | list | `[]` | Default tolerations for pod assignment (used when per-resource tolerations is empty) |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)
