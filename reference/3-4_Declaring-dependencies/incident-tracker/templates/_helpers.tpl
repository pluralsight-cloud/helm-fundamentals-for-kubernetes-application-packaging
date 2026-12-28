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

{{/* Database host: explicit value, else the subchart Service, else fail. */}}
{{- define "incident-tracker.dbHost" -}}
{{- if .Values.database.host }}
{{- .Values.database.host }}
{{- else if .Values.postgres.enabled }}
{{- printf "%s-postgres" .Release.Name }}
{{- else }}
{{- required "database.host is required when postgres.enabled=false" .Values.database.host }}
{{- end }}
{{- end }}

{{/* Name of the Secret holding the DB credentials. */}}
{{- define "incident-tracker.dbSecretName" -}}
{{- if .Values.database.existingSecret }}
{{- .Values.database.existingSecret }}
{{- else if .Values.postgres.enabled }}
{{- printf "%s-postgres-credentials" .Release.Name }}
{{- else }}
{{- required "database.existingSecret is required when postgres.enabled=false" .Values.database.existingSecret }}
{{- end }}
{{- end }}
