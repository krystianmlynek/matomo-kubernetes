{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "common.names.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Generic helper to construct image name with registry
Combines registry (from multiple sources with priority) and image name
Usage:
{{ include "matomo.images.render" ( dict "registry" (list .Values.component.imageRegistry .Values.global.imageRegistry) "image" .Values.component.image ) }}
*/}}
{{- define "matomo.images.render" -}}
{{- $registry := coalesce .registry "" -}}
{{- $image := required "Image name is required" .image -}}
{{- if $registry }}
    {{- printf "%s/%s" $registry $image -}}
{{- else -}}
    {{- printf "%s" $image -}}
{{- end -}}
{{- end -}}

{{/*
Return the proper image name with registry for Matomo
Usage:
{{ include "matomo.images.image" ( dict "imageRoot" .Values.matomo "global" .Values.global ) }}
*/}}
{{- define "matomo.images.image" -}}
{{- $registry := coalesce .imageRoot.imageRegistry .global.imageRegistry "" -}}
{{- include "matomo.images.render" ( dict "registry" $registry "image" .imageRoot.image ) -}}
{{- end -}}

{{/*
Return the proper image name with registry for Nginx
Usage:
{{ include "matomo.images.nginx" ( dict "componentNginx" .Values.matomo.dashboard.nginx "nginxRoot" .Values.nginx "global" .Values.global ) }}
Priority: component.nginx.imageRegistry > nginx.imageRegistry > global.imageRegistry
*/}}
{{- define "matomo.images.nginx" -}}
{{- $registry := coalesce .componentNginx.imageRegistry .nginxRoot.imageRegistry .global.imageRegistry "" -}}
{{- $image := coalesce .componentNginx.image .nginxRoot.image -}}
{{- include "matomo.images.render" ( dict "registry" $registry "image" $image ) -}}
{{- end -}}

{{/*
Return the proper image name with registry for FPM metrics
Usage:
{{ include "matomo.images.fpmMetrics" ( dict "fpmMetricsRoot" .Values.matomo.dashboard.fpmMetrics "global" .Values.global ) }}
*/}}
{{- define "matomo.images.fpmMetrics" -}}
{{- $registry := coalesce .fpmMetricsRoot.imageRegistry .global.imageRegistry "" -}}
{{- include "matomo.images.render" ( dict "registry" $registry "image" .fpmMetricsRoot.image ) -}}
{{- end -}}

{{/*
Return the proper imagePullPolicy
Usage:
{{ include "matomo.images.pullPolicy" ( dict "imageRoot" .Values.matomo "global" .Values.global ) }}
*/}}
{{- define "matomo.images.pullPolicy" -}}
{{- coalesce .imageRoot.imagePullPolicy .global.imagePullPolicy "IfNotPresent" -}}
{{- end -}}

{{/*
Return the proper imagePullPolicy for Nginx
Usage:
{{ include "matomo.images.nginx.pullPolicy" ( dict "componentNginx" .Values.matomo.dashboard.nginx "nginxRoot" .Values.nginx "global" .Values.global ) }}
*/}}
{{- define "matomo.images.nginx.pullPolicy" -}}
{{- coalesce .componentNginx.imagePullPolicy .nginxRoot.imagePullPolicy .global.imagePullPolicy "IfNotPresent" -}}
{{- end -}}

{{/*
Return the proper imagePullPolicy for FPM metrics
Usage:
{{ include "matomo.images.fpmMetrics.pullPolicy" ( dict "fpmMetricsRoot" .Values.matomo.dashboard.fpmMetrics "matomoRoot" .Values.matomo "global" .Values.global ) }}
*/}}
{{- define "matomo.images.fpmMetrics.pullPolicy" -}}
{{- coalesce .fpmMetricsRoot.imagePullPolicy .matomoRoot.imagePullPolicy .global.imagePullPolicy "IfNotPresent" -}}
{{- end -}}

{{/*
Base Kubernetes standard labels (used by all other label helpers)
Usage:
{{ include "matomo.labels.base" ( dict "context" $ "component" "dashboard" ) }}
*/}}
{{- define "matomo.labels.base" -}}
app.kubernetes.io/name: {{ include "common.names.fullname" .context }}
app.kubernetes.io/instance: {{ .context.Release.Name }}
app.kubernetes.io/version: {{ .context.Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .context.Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .context.Chart.Name .context.Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- if .component }}
app.kubernetes.io/component: {{ .component }}
{{- end }}
app.kubernetes.io/part-of: matomo
{{- end -}}

{{/*
Standard labels for all resources (base + custom labels)
Usage:
{{ include "matomo.labels.standard" ( dict "context" $ "component" "dashboard" ) | nindent 4 }}
*/}}
{{- define "matomo.labels.standard" -}}
{{- include "matomo.labels.base" . }}
{{- if .context.Values.matomo.extralabels }}
{{ toYaml .context.Values.matomo.extralabels }}
{{- end }}
{{- if .customLabels }}
{{ toYaml .customLabels }}
{{- end }}
{{- end -}}

{{/*
Match labels for selectors (only immutable labels)
Usage:
{{ include "matomo.labels.matchLabels" ( dict "context" $ "component" "dashboard" ) | nindent 6 }}
*/}}
{{- define "matomo.labels.matchLabels" -}}
app.kubernetes.io/name: {{ include "common.names.fullname" .context }}
app.kubernetes.io/instance: {{ .context.Release.Name }}
{{- if .component }}
app.kubernetes.io/component: {{ .component }}
{{- end }}
{{- end -}}

{{/*
Resource-level annotations
Usage:
{{ include "matomo.annotations.standard" ( dict "customAnnotations" .Values.componentAnnotations "context" $ ) | nindent 4 }}
*/}}
{{- define "matomo.annotations.standard" -}}
{{- if .context.Values.matomo.extraAnnotations }}
{{ toYaml .context.Values.matomo.extraAnnotations }}
{{- end }}
{{- if .customAnnotations }}
{{ toYaml .customAnnotations }}
{{- end }}
{{- end -}}

{{/*
Pod-level labels (base + common + pod + component-specific)
Usage:
{{ include "matomo.labels.pod" ( dict "componentLabels" .Values.dashboard.podLabels "context" $ "component" "dashboard" ) | nindent 8 }}
*/}}
{{- define "matomo.labels.pod" -}}
{{- include "matomo.labels.base" . }}
{{- if .context.Values.matomo.extralabels }}
{{ toYaml .context.Values.matomo.extralabels }}
{{- end }}
{{- if .context.Values.matomo.podLabels }}
{{ toYaml .context.Values.matomo.podLabels }}
{{- end }}
{{- if .componentLabels }}
{{ toYaml .componentLabels }}
{{- end }}
{{- end -}}

{{/*
Pod-level annotations (merges global pod annotations and component-specific pod annotations)
Usage:
{{ include "matomo.annotations.pod" ( dict "componentAnnotations" .Values.dashboard.podAnnotations "context" $ "checksumConfig" true ) | nindent 8 }}
*/}}
{{- define "matomo.annotations.pod" -}}
{{- if .checksumConfig }}
checksum/config: {{ include (print .context.Template.BasePath "/configmap-matomo.yaml") .context | sha256sum }}
{{- end }}
{{- if .context.Values.matomo.podAnnotations }}
{{ toYaml .context.Values.matomo.podAnnotations }}
{{- end }}
{{- if .componentAnnotations }}
{{ toYaml .componentAnnotations }}
{{- end }}
{{- end -}}

{{- define "matomo.images.pullSecrets" -}}
  {{- $pullSecrets := list }}

  {{- if .global }}
    {{- range .global.imagePullSecrets -}}
      {{- $pullSecrets = append $pullSecrets . -}}
    {{- end -}}
  {{- end -}}

  {{- range .images -}}
    {{- range .imagePullSecrets -}}
      {{- $pullSecrets = append $pullSecrets . -}}
    {{- end -}}
  {{- end -}}

  {{- if (not (empty $pullSecrets)) }}
imagePullSecrets:
    {{- range $pullSecrets }}
  - name: {{ . }}
    {{- end }}
  {{- end }}
{{- end -}}
{{- define "matomo.license" }}
{{- if .Values.matomo.license }}
- name: MATOMO_LICENSE
  valueFrom:
    secretKeyRef:
      name: {{ .Values.matomo.license.secretKeyRef.name }}
      key: {{ .Values.matomo.license.secretKeyRef.key }}
{{- end -}}
{{- end -}}
{{- define "matomo.init" -}}
initContainers:
  - name: matomo-init
    image: {{ include "matomo.images.image" ( dict "imageRoot" .Values.matomo "global" .Values.global ) }}
    securityContext:
      {{- include "matomo.securityContext.container" ( dict "context" . "type" "matomo" "custom" .Values.matomo.securityContext ) | nindent 6 }}
    imagePullPolicy: {{ include "matomo.images.pullPolicy" ( dict "imageRoot" .Values.matomo "global" .Values.global ) }}
    env:
    - name: MATOMO_FIRST_USER_NAME
      value: {{.Values.matomo.dashboard.firstuser.username}}
    - name: MATOMO_FIRST_USER_EMAIL
      value: {{.Values.matomo.dashboard.firstuser.email}}
    - name: MATOMO_FIRST_USER_PASSWORD
      value: {{.Values.matomo.dashboard.firstuser.password}}
    - name: MATOMO_DB_HOST
      value: {{.Values.db.hostname}}
    - name: MATOMO_DB_NAME
      value: {{.Values.db.name}}
{{ if .Values.db.prefix }}
    - name: MATOMO_DB_PREFIX
      value: {{.Values.db.prefix}}
{{- end }}
    - name: MATOMO_DB_USERNAME
      value: {{.Values.db.username}}
    - name: MATOMO_DB_PASSWORD
      valueFrom:
        secretKeyRef:
          name: {{ .Values.db.password.secretKeyRef.name }}
          key: {{ .Values.db.password.secretKeyRef.key }}
{{- include "matomo.license" . | nindent 4 }}
{{- if .Values.matomo.persistence.enabled }}
    command:
      - sh
      - -c
      - |
        echo "=== Starting init container ==="
        rsync -crlOt --no-owner --no-group --no-perms /usr/src/matomo/ /var/www/html/
        echo "=== Rsync completed ==="
        echo "chmod -R 770 /var/www/html/config /var/www/html/tmp"
        echo "=== Permissions set ==="
        ls -la /var/www/html/config/
        sleep 20
        if [ ! -f /var/www/html/config/config.ini.php ]; then
          echo "=== Config does NOT exist - running first install ==="
          cd /var/www/html
          {{.Values.matomo.installCommand}}
          echo "=== Install completed ==="
        else
          echo "=== Config EXISTS - skipping install (pod restart) ==="
        fi
        echo "=== Init container finished ==="
{{- else }}
    command:
      - sh
      - -c
      - |
        echo "=== Starting init container (no persistence) ==="
        rsync -crlOt --no-owner --no-group --no-perms /usr/src/matomo/ /var/www/html/
        echo "=== Rsync completed ==="
        {{.Values.matomo.installCommand}}
        echo "=== Install completed ==="
        echo "=== Init container finished ==="
{{- end }}
    {{- if .Values.matomo.initResources }}
    resources:
      {{- toYaml .Values.matomo.initResources | nindent 6 }}
    {{- end }}
    volumeMounts:
      - name: matomo-data
        mountPath: /var/www/html
      - name: matomo-configuration
        mountPath: /tmp/matomo/
        readOnly: true
{{- end -}}

{{/*
Tracker ingress backend helper
Generates the backend configuration for tracker ingress paths
Usage: {{ include "matomo.tracker.ingress.backend" $ }}
*/}}
{{- define "matomo.tracker.ingress.backend" -}}
name: {{ include "common.names.fullname" . }}-tracker
port:
  number: {{ .Values.matomo.tracker.service.port }}
{{- end -}}

{{/*
Container securityContext helper
Renders securityContext with defaults or full override from values.
Usage:
  {{ include "matomo.securityContext.container" ( dict "context" $ "type" "matomo" "custom" .Values.matomo.securityContext ) | nindent 8 }}
  {{ include "matomo.securityContext.container" ( dict "context" $ "type" "nginx" "custom" .Values.nginx.securityContext ) | nindent 8 }}
  {{ include "matomo.securityContext.container" ( dict "context" $ "type" "matomo" "custom" .Values.matomo.dashboard.fpmMetrics.securityContext ) | nindent 8 }}
type: "matomo" | "nginx" (runAsUser from matomo or nginx; fpmMetrics uses matomo)
custom: optional dict from values; if set, used as full securityContext
*/}}
{{- define "matomo.securityContext.container" -}}
{{- $ctx := .context -}}
{{- $type := .type -}}
{{- $custom := .custom | default dict -}}
{{- if not (empty $custom) }}
{{- toYaml $custom -}}
{{- else -}}
runAsUser: {{ if eq $type "nginx" }}{{ $ctx.Values.nginx.runAsUser }}{{ else }}{{ $ctx.Values.matomo.runAsUser }}{{ end }}
privileged: false
allowPrivilegeEscalation: false
{{- end -}}
{{- end -}}

{{/*
NodeSelector: use per-resource value when non-empty, otherwise global.
Usage: {{ include "matomo.nodeSelector" ( dict "context" $ "componentValue" .Values.matomo.dashboard.nodeSelector ) | nindent 6 }}
*/}}
{{- define "matomo.nodeSelector" -}}
{{- $local := .componentValue | default dict -}}
{{- $global := .context.Values.nodeSelector | default dict -}}
{{- $use := $global -}}
{{- if not (empty $local) }}{{ $use = $local }}{{ end -}}
{{- if not (empty $use) }}
nodeSelector:
  {{- toYaml $use | nindent 2 }}
{{- end -}}
{{- end -}}

{{/*
Tolerations: use per-resource value when non-empty, otherwise global.
Usage: {{ include "matomo.tolerations" ( dict "context" $ "componentValue" .Values.matomo.dashboard.tolerations ) | nindent 6 }}
*/}}
{{- define "matomo.tolerations" -}}
{{- $local := .componentValue | default list -}}
{{- $global := .context.Values.tolerations | default list -}}
{{- $use := $global -}}
{{- if not (empty $local) }}{{ $use = $local }}{{ end -}}
{{- if not (empty $use) }}
tolerations:
  {{- toYaml $use | nindent 2 }}
{{- end -}}
{{- end -}}