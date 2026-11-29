#!/bin/sh
set -e


{{#if dotter.packages.system}}
systemctl enable --now keyd
keyd reload
systemctl restart NetworkManager
{{/if}}
