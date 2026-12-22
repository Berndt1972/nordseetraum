#!/usr/bin/perl
# Mini-Webserver zur lokalen Vorschau (ohne Zusatzsoftware).
# Aufruf im Projektordner:  perl tools/server.pl   ->  http://localhost:8080
use strict; use warnings;
use IO::Socket::INET; use File::Basename qw(dirname); use Cwd qw(abs_path);
my $root = abs_path(dirname(__FILE__) . "/..");
my $port = $ARGV[0] || 8080;
my %typ = (html=>"text/html; charset=utf-8", css=>"text/css", js=>"text/javascript", svg=>"image/svg+xml", webp=>"image/webp", png=>"image/png", jpg=>"image/jpeg", ico=>"image/x-icon", txt=>"text/plain; charset=utf-8", xml=>"application/xml");
my $srv = IO::Socket::INET->new(LocalAddr=>"127.0.0.1", LocalPort=>$port, Listen=>10, ReuseAddr=>1) or die "Port $port belegt? $!\n";
print "Vorschau läuft: http://localhost:$port  (Strg+C zum Beenden)\n";
$SIG{CHLD} = "IGNORE";
while (my $c = $srv->accept) {
  my $req = <$c> // ""; while (my $l = <$c>) { last if $l =~ /^\r?\n$/ }
  my ($pfad) = $req =~ m{^GET\s+(\S+)};
  $pfad //= "/"; $pfad =~ s/\?.*//; $pfad =~ s/%([0-9A-Fa-f]{2})/chr hex $1/ge;
  $pfad .= "index.html" if $pfad =~ m{/$};
  my $datei = "$root$pfad";
  if ($pfad =~ /\.\./ || !-f $datei) { print $c "HTTP/1.0 404 Not Found\r\nContent-Type: text/plain\r\n\r\n404"; close $c; next; }
  my ($ext) = $datei =~ /\.(\w+)$/;
  open my $fh, "<:raw", $datei; local $/; my $d = <$fh>; close $fh;
  print $c "HTTP/1.0 200 OK\r\nContent-Type: " . ($typ{lc($ext // "")} // "application/octet-stream") . "\r\nContent-Length: " . length($d) . "\r\n\r\n", $d;
  close $c;
}
