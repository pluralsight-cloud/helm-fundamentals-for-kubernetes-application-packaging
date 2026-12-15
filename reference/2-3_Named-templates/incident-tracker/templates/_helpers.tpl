{{/* Chart name */}}
{{- define "incident-tracker.name" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Resource name */}}
{{- define "incident-tracker.fullname" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Selector labels */}}
{{- define "incident-tracker.selectorLabels" -}}
app.kubernetes.io/name: {{ include "incident-tracker.name" . }}
app.kubernetes.io/component: api
{{- end }}

{{/* Common labels */}}
{{- define "incident-tracker.labels" -}}
{{ include "incident-tracker.selectorLabels" . }}
{{- end }}
