set ns [new Simulator]

set nf [open sliding_window.nam w]
$ns namtrace-all $nf

set tf [open sliding_window.tr w]
$ns trace-all $tf

proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exit 0
}

set node1 [$ns node]
set node2 [$ns node]

$ns duplex-link $node1 $node2 1Mb 10ms DropTail

set window_size 4
set packet_size 500

set tcp [new Agent/TCP]
$tcp set window_ $window_size
$tcp set packetSize_ $packet_size
$ns attach-agent $node1 $tcp

set sink [new Agent/TCPSink]
$ns attach-agent $node2 $sink

$ns connect $tcp $sink

set ftp [new Application/FTP]
$ftp attach-agent $tcp

$ns at 0.5 "$ftp start"
$ns at 4.5 "$ftp stop"
$ns at 5.0 "finish"

$ns run
