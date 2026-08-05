Having to actually try to get into a queue sucks.. this AutoHotkey script is the solution

## THIS DOES NOT BYPASS QUEUES! IT JUST GETS YOU INTO THE QUEUE

### How it works
1. Presses join button
2. Looks for red "Full Server" text
    1. If present, clicks cancel button
    2. If not present, stops script
3. Repeats until red not found

## Requirements

- [AutoHotkey v2](https://github.com/AutoHotkey/AutoHotkey)
- Function keys

## Set up macro

1. Download and open the `ReforgerQueueMacro.ahk` file

2. In Arma Reforger, search for your server (search by the servers full name, so it is the only one)

3. Calibrate (see below)

4. Start (F9). It will auto stop once you are in the queue

## Calibration/Keybinds

The first time you run the script you will need to set the locations. This is a one time thing unless you delete the `config.ini` file that it generates

Press the following keys when hovering over the repsective location:

`F6` - **Join/play button**

`F7` - **Cancel button** (ESC) when full server dialogue is visible (waiting in queue/queue is full)

`F8` - Any part of the **red "Full Server"** text. The tip of your mouse pointer must be ON the red. It needs to grab the color 

`F9` - Start/stop the script

> After you calibrate, you should only need to start it (F9), the config.ini file will remember the saved positions of the buttons/text.
> If you change anything that would result in the colors of your monitor or the buttons/UI being in slightly different places, you will need to recalibrate.

If the red color set is not detected, the script will assume you are in the queue, make a sound, and stop.
