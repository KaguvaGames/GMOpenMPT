#!/bin/bash
# From the laptop: sends the recogniser to the Mac and tests it there
cd "$(dirname "$0")/../.."; S=source/GMOpenMPT_gml/extensions/GMOpenMPT/source/src/core
tar cf - tests $S | ssh macmini 'mkdir -p ~/Github/GMOpenMPT && cd ~/Github/GMOpenMPT && rm -rf '$S' && tar xf -' && ssh macmini "SAN=$SAN bash ~/Github/GMOpenMPT/tests/run.sh $*"
