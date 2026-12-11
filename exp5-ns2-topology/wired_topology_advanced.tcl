# Experiment 5 - Advanced Wired Topology in NS2
# Six-node network with one TCP/FTP flow and two UDP/CBR flows.
#
# Topology:
#
# n0 ----\
#         \
# n1 ------ n2 ------ n3
#         /  |          \
# n4 ----/   |           n5
#
# n2 is the central node. The n2-n5 link is deliberately slower to create
# a bottleneck. The bottleneck uses an SFQ queue.

# Create simulator
set ns [new Simulator]

# Define flow colours
$ns color 1 Blue
$ns color 2 Red
$ns color 3 Green

# Open NAM and general trace files
set nf [open advanced.nam w]
set tf [open advanced.tr w]
$ns namtrace-all $nf
$ns trace-all $tf

# Finish procedure
proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exec nam advanced.nam &
    exit 0
}

# Create six nodes
set n0 [$ns node]
set n1 [$ns node]
set n2 [$ns node]
set n3 [$ns node]
set n4 [$ns node]
set n5 [$ns node]

# Create links around the central node
$ns duplex-link $n0 $n2 2Mb 10ms DropTail
$ns duplex-link $n1 $n2 2Mb 10ms DropTail
$ns duplex-link $n2 $n3 2Mb 10ms DropTail
$ns duplex-link $n2 $n4 2Mb 10ms DropTail

# Slower bottleneck link to make queue behaviour visible
$ns duplex-link $n2 $n5 512Kb 20ms SFQ
$ns queue-limit $n2 $n5 10

# Set link layout for NAM
$ns duplex-link-op $n0 $n2 orient right-down
$ns duplex-link-op $n1 $n2 orient right-up
$ns duplex-link-op $n2 $n3 orient right
$ns duplex-link-op $n2 $n4 orient left
$ns duplex-link-op $n2 $n5 orient right-down
$ns duplex-link-op $n2 $n5 queuePos 0.5

# ------------------------------------------------------------
# FLOW 1: TCP + FTP from n0 to n4
# ------------------------------------------------------------

set tcp0 [new Agent/TCP]
$tcp0 set class_ 1
$ns attach-agent $n0 $tcp0

set sink0 [new Agent/TCPSink]
$ns attach-agent $n4 $sink0

$ns connect $tcp0 $sink0

set ftp0 [new Application/FTP]
$ftp0 attach-agent $tcp0

# ------------------------------------------------------------
# FLOW 2: UDP + CBR from n1 to n5
# ------------------------------------------------------------

set udp0 [new Agent/UDP]
$udp0 set class_ 2
$ns attach-agent $n1 $udp0

set null0 [new Agent/Null]
$ns attach-agent $n5 $null0

$ns connect $udp0 $null0

set cbr0 [new Application/Traffic/CBR]
$cbr0 set packetSize_ 1000
$cbr0 set interval_ 0.01
$cbr0 attach-agent $udp0

# ------------------------------------------------------------
# FLOW 3: UDP + CBR from n3 to n5
# ------------------------------------------------------------

set udp1 [new Agent/UDP]
$udp1 set class_ 3
$ns attach-agent $n3 $udp1

set null1 [new Agent/Null]
$ns attach-agent $n5 $null1

$ns connect $udp1 $null1

set cbr1 [new Application/Traffic/CBR]
$cbr1 set packetSize_ 1000
$cbr1 set interval_ 0.008
$cbr1 attach-agent $udp1

# ------------------------------------------------------------
# Schedule application events
# ------------------------------------------------------------

$ns at 0.5 "$ftp0 start"
$ns at 1.0 "$cbr0 start"
$ns at 2.0 "$cbr1 start"

$ns at 7.0 "$cbr1 stop"
$ns at 8.0 "$cbr0 stop"
$ns at 8.5 "$ftp0 stop"

# Finish after all traffic has stopped
$ns at 9.0 "finish"

# Run simulation
$ns run
