import plistlib
import os
p=os.path.expanduser('~/Library/Preferences/com.apple.garageband10.plist')
d=plistlib.load(open(p,'rb'))
for k in list(d):
    v=d[k]
    if 'Untitled.band' in repr(v): print('drop',k); del d[k]
plistlib.dump(d,open(p,'wb'),fmt=plistlib.FMT_BINARY)
