# What Perl scripts do most: hashes, patterns, split and join, sorting. usage: work.pl SIZE
my $x = 42; sub rnd { $x = ($x * 1103515245 + 12345) % 2147483648; int($x / 65536) % $_[0] }
my (%n, @l); for my $i (1 .. $ARGV[0]) { my $s = "user" . rnd(5000) . ":" . rnd(100000) . ":/home/dir" . rnd(100); push @l, $s; my @f = split /:/, $s; $n{$f[0]} += $f[1]; }
my $k = 0; for (@l) { s/(\d+)/<$1>/g; $k += length; $k++ if /dir<7/ } my @s = sort { $n{$a} <=> $n{$b} || $a cmp $b } keys %n; print "$k $s[0] ", scalar(@s), "\n";
