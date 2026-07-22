# GuitarChorder
Python script to generate guitar chords for Reaper.

This extension I wrote is more than 12 years old, but it never got it's own thread. I thought it would be nice, as today I refactored the code and made it a little better...

GuitarChorder is a simple plugin, but powerful. It can draw from all (380!) possible guitar chords, and places them in position: 1 to 7. Zero means: don't draw.

It is possible to choose a few attacks, from strumming, to fingerpicking styles. Making MIDI guitars much more believable. 

<img src="https://i.imgur.com/gTBFQzU.png" />

The Python file: 

https://raw.githubusercontent.com/flaneurette/GuitarChorder/refs/heads/master/GuitarChorder.py

Can be added by right clicking in the MIDI editor menu > customize toolbar > add > new action > load reascript > select it > select/close. 

Then  apply.

It is added to ReaPack/ReaScripts as well.

Requirements:
- Python
- SWS extension, if possible. https://standingwaterstudios.com/

Should work on Window, Linux, and (perhaps) Mac. Mac has not been tested.

Reaper forum discussion: https://forum.cockos.com/showthread.php?t=310229
