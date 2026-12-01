# WIP

# DIY Dual Azipod Controller for Virtual Sailor NG

This project is a DIY dual azipod controller designed for [Virtual Sailor NG](https://www.hangsim.com/vs/). It consists of two independent control units, each providing throttle and azimuth (rotation) control.

An AS5600 magnetic rotary sensor detects the azipod direction, while a linear potentiometer controls the throttle.

![Prototype](imgs/prototype.jpg)

## Components and materials

### Electronics

- 2 × WeMos D1 Mini ESP8266 development boards
- 2 × AS5600 magnetic rotary sensors
- 2 × 10 kΩ linear potentiometers
- 2 × stripboards (perfboards)
- Wires and pin headers
- 2 × 18650 rechargeable batteries + power bank case for each

### Mechanical parts

- 8 mm diameter aluminum rod (for the handles and rotating shafts)
- 2 × 6–8 mm flexible shaft couplings (for connecting the throttle shafts to the potentiometers)
- 2 × ball bearing pillow blocks, 8 mm
- 4 × flanged shaft couplings, 8 mm inner diameter
- 2 × aluminum disks, 60 mm diameter and 4 mm thick
- 2 × 5 mm steel balls (from bearings)
- 2 × springs (ballpoint pen springs work)
- 2 × L-shaped brackets for mounting the potentiometers
- Screws and other mounting hardware

### Wooden parts

- 2 × wooden mounting plates, 9 × 15 × 1.8 cm
- 1 × wooden base plate, 60 × 20 × 1.8 cm

## Tools required

- Jigsaw
- Drill
- Pipe bender
- Soldering iron
- Sandpaper

## Mechanical construction

### Step 1: Prepare the base

Cut the wooden base plate to 60 × 20 cm. Cut two smaller mounting plates (9 × 15 cm) for the individual control units.

### Step 2: Build the azipod handles

Bend the 8 mm aluminum rods into the desired handle shape using a pipe bender.

The vertical part of each handle acts as the azipod rotation shaft. Mount it using the flanged couplings attached to the wooden mounting plate.

### Step 3: Install the rotary detent mechanism

Attach a 60 mm aluminum disk to each rotating handle assembly.

The detent mechanism consists of a spring-loaded 5 mm steel ball that presses against the disk, providing tactile feedback and helping the handle stay in position.

### Step 4: Install the throttle mechanism

Mount each throttle handle's horizontal shaft using an 8 mm pillow block bearing.

Connect the shaft to the 10 kΩ potentiometer using a flexible 6–8 mm shaft coupling. Use an L-shaped bracket to secure the potentiometer.

This allows throttle movement to be detected independently of azipod rotation.

## Electronics

### Step 5: Install the rotation sensors

Mount one AS5600 magnetic rotary sensor on each control unit.

Attach a small magnet concentrically to the end of the rotating shaft. The magnet must be positioned close to the AS5600 sensor, with the correct alignment and air gap.

The sensor measures the shaft's angular position without physical contact.

### Step 6: Wire the electronics

Each control unit has its own WeMos D1 Mini ESP8266 board.

Connect the AS5600 sensor and throttle potentiometer to the corresponding development board. Use stripboard to make the connections more permanent and organize the wiring.

## Software and calibration

### TODO

Upload the controller firmware to both WeMos D1 Mini boards and configure Virtual Sailor NG to recognize the controllers.

Calibrate the throttle potentiometers and AS5600 sensors to ensure that the full mechanical range corresponds to the desired throttle and azipod rotation range.

Check that both controllers operate independently and that their inputs are correctly recognized by the simulator.


## Make /dev/uinput accessible

1. Create the following udev rule:

```bash
/etc/udev/rules.d/91-uinput.rules
```

```bash
KERNEL=="uinput", SUBSYSTEM=="misc", GROUP="input", MODE:="0660", OPTIONS+="static_node=uinput"
```

2. Add your user to the `input` group

```bash
sudo usermod -aG input $USER
```

3. Reboot.

4. Check the permissions on `/dev/uinput`.

```bash
 $ ls -al /dev/uinput

crw-rw---- 1 root input 10, 223 Oct 27 11:58 /dev/uinput
```
