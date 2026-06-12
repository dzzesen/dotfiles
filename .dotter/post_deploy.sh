#!/bin/sh
set -e

{{#if dotter.packages.home}}
systemctl --user daemon-reload
{{/if}}

{{#if dotter.packages.system}}
systemctl enable --now keyd
keyd reload
systemctl restart NetworkManager
{{/if}}
