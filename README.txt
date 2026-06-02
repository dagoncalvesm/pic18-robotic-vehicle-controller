# PIC18F4321 Robotic Vehicle Controller

## Overview

This project consists of a complete embedded control system developed in Assembly for the PIC18F4321 microcontroller.

The system controls a small robotic vehicle using a joystick interface, allowing manual driving, cruise mode operation, route recording, and autonomous route playback.

The entire application was implemented at low level using Assembly language, including PWM generation, ADC acquisition, interrupt handling, timing control, memory management, and user interface logic.

---

## Features

### Manual Control

* Real-time joystick control.
* Steering control using a servo motor.
* Speed and direction control using a DC motor.
* Visual feedback through LEDs and displays.

### Cruise Mode

* Steering remains under joystick control.
* Vehicle maintains the current speed automatically.

### Route Recording

The system can record:

* Steering position.
* Motor speed.
* Time interval between movements.

Recorded data is stored in RAM and can later be replayed automatically.

### Autonomous Playback

Previously recorded routes can be reproduced without user interaction.

The system restores:

* Steering commands.
* Motor commands.
* Timing between movements.

allowing the vehicle to follow the recorded path.

### Inactivity Alarm

An inactivity timer monitors user interaction.

If no control changes are detected for a predefined period:

* Alarm output is activated.
* Visual indication is generated.

---

## Hardware Components

* PIC18F4321 Microcontroller
* Analog Joystick
* Servo Motor
* DC Motor
* LED Bar Display
* Seven-Segment Display
* Push Buttons
* Status LEDs
* Custom Perfboard PCB

---

## Software Architecture

### ADC Acquisition

The joystick X and Y axes are acquired through the internal ADC module.

* X-axis controls steering.
* Y-axis controls motor speed and direction.

### PWM Generation

PWM signals are generated entirely in software using:

* Timer0 interrupts
* Duty cycle tables stored in Flash memory
* Real-time pulse generation

Separate PWM outputs are used for:

* Servo control
* DC motor control

### Interrupt System

Timer0 generates periodic interrupts every 20 ms.

The interrupt routine handles:

* PWM generation
* Timekeeping
* Route playback timing
* System monitoring

### Memory Management

Route information is stored dynamically using:

* FSR registers
* Indirect memory addressing
* Sequential storage of control states

Stored parameters include:

* Steering position
* Motor position
* Time interval

---

## Operating Modes

| Mode      | Description               |
| --------- | ------------------------- |
| Manual    | Direct joystick control   |
| Cruise    | Constant speed mode       |
| Record    | Records vehicle movements |
| Automatic | Replays recorded routes   |

---

## Technologies Used

* PIC18F4321
* Assembly Language (Microchip PIC18)
* MPLAB
* ADC Peripheral
* Timer0 Interrupts
* Software PWM
* Embedded Systems Design

---

## Demonstration

Project demonstration video:

https://www.youtube.com/watch?v=bCXdXIGRp9k

---

## Project Highlights

This project was developed entirely in Assembly language without the use of high-level libraries.

Key engineering concepts demonstrated include:

* Real-time embedded programming
* Interrupt-driven design
* PWM signal generation
* Analog signal processing
* State machine implementation
* Memory management using pointers
* Low-level hardware control

---

## Author

Diego André Gonçalves

Bachelor's Degree in Telecommunications Systems Engineering

La Salle – Universitat Ramon Llull
