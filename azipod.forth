WIFI load
NETCON load

FALSE constant: STARBOARD

( *** I2C AS5600 sensor *** )

5 ( D1 SCL ) constant: SCL
4 ( D2 SDA ) constant: SDA
16r36        constant: I2C-SLAVE
0            constant: I2C-BUS
2 ( 400K )   constant: I2C-FREQ

exception: EI2C

2 buffer:  as5600-buf
1 buffer:  as5600-reg-angle
1 buffer:  as5600-reg-status

16r0E as5600-reg-angle  c!
16r0B as5600-reg-status c!

180 init-variable: angle

: i2c-check ( code -- | throws:EI2C ) 0<> if EI2C throw then ;

: as5600-init ( -- ) I2C-FREQ SDA SCL I2C-BUS i2c-init i2c-check ;

: as5600-read-register ( len as5600-buf reg-addr -- )
  I2C-SLAVE I2C-BUS i2c-read-slave i2c-check ;

: as5600-read-status ( -- n )
  1 as5600-buf as5600-reg-status as5600-read-register
  as5600-buf c@ ;

\ bit:   7 6  5   4   3  2 1 0
\        - -  MD  ML MH  - - -
: as5600-magnet-detected? ( -- bool ) as5600-read-status 32 and 0<> ;

: as5600-read-angle ( -- n )
  2 as5600-buf as5600-reg-angle as5600-read-register
  as5600-buf    c@ 8 lshift
  as5600-buf 1+ c@   or
  360 *  12   rshift ;

( *** Potentiometer analog input *** )

0 init-variable: throttle
0 init-variable: filtered

: potmeter-init ( -- )
  adc-read 10 * filtered ! ;

: potmeter-read ( -- n )
  adc-read
  8 1 do
    1 ms
    adc-read +
  loop
  3 rshift  \ div by 8
  dup 1023 > if drop 1023 then ;

\ EMA with alpha = 0.2
\ y(n) = 0.2 * x(n) + 0.8 * y(n-1)
: filter ( raw -- filtered )
  10 *
  2 *
  filtered @ 8 * +
  10 /
  dup filtered !
  10 / ;

( *** Networking *** )

\ Low  0  -  9 bit (10): Throttle turn (0-1023)
\ Mid  10 - 18 bit ( 9): Angle (0-359)
\ Mid  19 - 30 bit (12): Id (changes only when state changes)
\ High 31      bit (1): 1 if Starboard 0 if port
\ F|SSSSSSSSSSSS|AAAAAAAAA|TTTTTTTTTT
4 buffer: packet

0   init-variable: id
0   init-variable: socket
ms@ init-variable: last-change-ms

variable: has-change

"192.168.0.151" 6589
  constant: SERVER_PORT
  constant: SERVER_IP

: flag ( n -- n )
  STARBOARD if
    16r80000000 or
  else
    16r7FFFFFFF and
  then ;

: new-id ( -- )
  id @ 1+ 16rFFF and id ! ;

: make-packet ( -- )
  has-change @ if new-id then
  id       @ 16rFFF and 19 lshift
  angle    @ 16r1FF and 10 lshift or
  throttle @ 16r3FF and or
  flag
  packet ! ;

: connect ( -- )
  socket @ 0<> if socket @ netcon-dispose then
  SERVER_PORT SERVER_IP UDP netcon-connect socket ! ;

: send ( -- )
  make-packet
  socket @ packet 4 netcon-send-buf ;

( *** Main *** )

1    constant: MIN_CHANGE
50   constant: DELAY ( ms )
5000 constant: IDLE_TIMEOUT ( ms )

: changed? ( a b -- bool ) - abs MIN_CHANGE >= ;
: should-send? ( -- bool )
  ms@ last-change-ms @ -
  dup IDLE_TIMEOUT < swap 0< or ;

: note-change ( -- )
  TRUE has-change !
  ms@ last-change-ms ! ;

: poll-potmeter ( -- )
  potmeter-read
  filter
  dup throttle @ changed? if
    print: "Throttle: " dup . cr
    throttle !
    note-change
  else
    drop
  then ;

: poll-as5600 ( -- )
  as5600-magnet-detected? if
    as5600-read-angle
    dup angle @ <> if
      print: "Angle: " dup . cr
      angle !
      note-change
    else
      drop
    then
  then ;

: poll-sensors ( -- )
  FALSE has-change !
  poll-potmeter
  poll-as5600
  should-send? if send then
  DELAY ms ;

: name ( -- s )
  STARBOARD if
    "Starboard Azipod"
  else
    "Port Azipod"
  then ;

: main ( -- )
  cr name type
  println: " ready."
  as5600-init
  potmeter-init
  connect
  begin
    ['] poll-sensors catch
    case
      EI2C of
        println: 'I2C error.'
      endof
      ENETCON of
        println: 'Network error.'
        connect
      endof
      throw
    endcase
  again ;

main
