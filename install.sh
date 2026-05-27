#!/usr/bin/env bash
set -euo pipefail

package_id="io.github.itonia149.screen-mirror-widget"

if kpackagetool6 --type Plasma/Applet --list | grep -q "$package_id"; then
    kpackagetool6 --type Plasma/Applet --upgrade .
else
    kpackagetool6 --type Plasma/Applet --install .
fi

echo "Installed $package_id"
echo "Add it from Plasma's widget picker as: Screen Mirror Widget"
