{{/* Chart name */}}
{{- define "incident-tracker.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Resource name */}}
{{- define "incident-tracker.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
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
