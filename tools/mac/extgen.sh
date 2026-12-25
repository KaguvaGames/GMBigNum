#!/bin/bash
# Regenerates the glue code after a change of the API (laptop): spec.gmidl -> Mac (extgen) -> back here.
# MAC_SSH: extra ssh options for the Mac (for example -o HostName=<its address> when its .local name fails).
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh $MAC_SSH macmini 'cd ~/Github/GMBigNum/source/GMBigNum_gml/extensions/GMBigNum/source && ~/tools/extgen/extgen --config config.json'
bash tools/mac/pull_generated.sh
perl tools/mac/patch_ios_min.pl
perl tools/patch_extcore_web.pl source/GMBigNum_gml/scripts/ExtensionCore_api/ExtensionCore_api.gml
python tools/sync_yy.py
