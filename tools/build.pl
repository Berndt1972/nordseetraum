#!/usr/bin/perl
# ==========================================================================
#  Nordseetraum – Seitengenerator
#  Baut aus den Inhalten in src/seiten/*.html fertige, statische HTML-Seiten
#  (gemeinsamer Kopf, Menü, Fußzeile, Kacheln, Galerien, Vor/Zurück-Links).
#
#  Aufruf (im Projektordner):   perl tools/build.pl
#  Perl ist auf jedem Mac bereits installiert.
# ==========================================================================
use strict;
use warnings;
use utf8;
use open qw(:std :encoding(UTF-8));
use File::Basename qw(dirname);
use Cwd qw(abs_path);

my $root = abs_path(dirname(__FILE__) . "/..");
chdir $root or die "Kann nicht nach $root wechseln: $!";

# --------------------------------------------------------------------------
#  Seitenstruktur: Gruppen -> [Datei, Menütext, Kachel-Hinweis, Icon]
# --------------------------------------------------------------------------
my @GRUPPEN = (
  [ "Ankommen", [
    [ "anfahrt",       "Anfahrt",        "Route zum Mellumring 42", "route" ],
    [ "parken",        "Parken",         "Carport am Haus",         "parken" ],
    [ "tuerschloss",   "Türschloss",     "Tedee Go & PIN-Code",     "schloss" ],
  ]],
  [ "In der Wohnung", [
    [ "heizungen",     "Heizungen",      "Infrarot, Nachtspeicher, Bad", "thermo" ],
    [ "lampen",        "Lampen",         "Licht & Fernbedienungen", "lampe" ],
    [ "rollos",        "Rollos",         "Vorsichtig bedienen",     "rollo" ],
    [ "fernseher",     "Fernseher",      "Google TV & waipu.tv",    "tv" ],
    [ "kueche",        "Küche",          "Das versteckte Fach",     "topf" ],
    [ "waschtrockner", "Waschtrockner",  "Strom & Wasserhahn",      "wasch" ],
    [ "grillen",       "Grillen",        "Elektrogrill auf der Terrasse", "flamme" ],
    [ "muell",         "Müllentsorgung", "Trennen & Tonnen",        "muell" ],
  ]],
  [ "Rund um Burhave", [
    [ "einkaufen",     "Einkaufen",      "Supermärkte & Bäcker",    "wagen" ],
    [ "restaurants",   "Restaurants",    "Gut essen in Burhave",    "besteck" ],
    [ "drinks",        "Drinks",         "Strandbar & Co.",         "glas" ],
    [ "unternehmungen","Unternehmungen", "Ausflüge & Tipps",        "kompass" ],
    [ "freizeitparks", "Freizeitparks",  "Jaderpark & Karls",       "ticket" ],
    [ "elektroautos",  "Elektroautos",   "Ladesäulen in der Nähe",  "blitz" ],
    [ "infos",         "Infos vor Ort",  "Tourist-Information",     "info" ],
  ]],
  [ "Zum Schluss", [
    [ "bilder",        "Bilder",         "Fotos der Wohnung",       "bild" ],
    [ "abreise",       "Tag der Abreise","Checkliste zum Abhaken",  "koffer" ],
  ]],
);

my %ICON = (
  route   => '<path d="M9 4 3 6v14l6-2 6 2 6-2V4l-6 2-6-2z"/><path d="M9 4v14M15 6v14"/>',
  parken  => '<rect x="3" y="3" width="18" height="18" rx="4"/><path d="M9 17V7h4a3 3 0 0 1 0 6H9"/>',
  schloss => '<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/><circle cx="12" cy="16" r="1.4"/>',
  thermo  => '<path d="M14 14.76V4a2 2 0 0 0-4 0v10.76a4 4 0 1 0 4 0z"/><path d="M12 9v7"/>',
  lampe   => '<path d="M9 18h6M10 22h4"/><path d="M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.2 1 2V18h6v-1.3c0-.8.4-1.5 1-2A7 7 0 0 0 12 2z"/>',
  rollo   => '<path d="M3 3h18M5 3v12h14V3M5 7h14M5 11h14M12 15v3"/><circle cx="12" cy="20" r="1.5"/>',
  tv      => '<rect x="2" y="4" width="20" height="13" rx="2"/><path d="M8 21h8M12 17v4"/>',
  topf    => '<path d="M4 10h16v7a3 3 0 0 1-3 3H7a3 3 0 0 1-3-3v-7z"/><path d="M2 10h20M9 6.5c0-1 1-1 1-2.5M14 6.5c0-1 1-1 1-2.5"/>',
  wasch   => '<rect x="4" y="2" width="16" height="20" rx="2"/><circle cx="12" cy="13" r="5"/><path d="M8 6h.01M11 6h.01"/>',
  flamme  => '<path d="M12 22c4 0 7-2.7 7-7 0-4-3-6-4-10-2 2-3 4-3 6-1-1-2-2-2-4-2 2-5 5-5 8 0 4.3 3 7 7 7z"/>',
  muell   => '<path d="M3 6h18M8 6V4h8v2M6 6l1 15h10l1-15M10 11v6M14 11v6"/>',
  wagen   => '<circle cx="9" cy="20" r="1.5"/><circle cx="18" cy="20" r="1.5"/><path d="M2 3h3l2.7 12.4a2 2 0 0 0 2 1.6h7.6a2 2 0 0 0 2-1.6L21 8H6"/>',
  besteck => '<path d="M5 2v8a2 2 0 0 0 4 0V2M7 12v10M17 2c-2 0-3 2-3 6s1 5 3 5v9"/>',
  glas    => '<path d="M4 3h16l-8 9-8-9zM12 12v9M8 21h8"/>',
  kompass => '<circle cx="12" cy="12" r="10"/><path d="m16 8-2.5 5.5L8 16l2.5-5.5z"/>',
  ticket  => '<path d="M3 7a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v3a2 2 0 0 0 0 4v3a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-3a2 2 0 0 0 0-4z"/><path d="M14 5v2M14 11v2M14 17v2"/>',
  blitz   => '<path d="M13 2 4 14h7l-1 8 9-12h-7z"/>',
  info    => '<circle cx="12" cy="12" r="10"/><path d="M12 16v-4M12 8h.01"/>',
  bild    => '<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-5-5L5 21"/>',
  koffer  => '<rect x="3" y="7" width="18" height="13" rx="2"/><path d="M8 7V5a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2M3 13h18"/>',
);

my $LOGO = '<svg viewBox="0 0 40 40" aria-hidden="true"><circle cx="20" cy="20" r="20" fill="#b5553a"/><circle cx="26" cy="13" r="4.5" fill="#ffd9cb"/><path d="M7 23c3.2 0 3.2-2.6 6.5-2.6s3.2 2.6 6.5 2.6 3.2-2.6 6.5-2.6S29.7 23 33 23M7 29c3.2 0 3.2-2.6 6.5-2.6s3.2 2.6 6.5 2.6 3.2-2.6 6.5-2.6S29.7 29 33 29" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/></svg>';

# --------------------------------------------------------------------------
#  Hilfsfunktionen
# --------------------------------------------------------------------------
sub esc { my $s = shift // ""; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s =~ s/"/&quot;/g; return $s; }
sub icon { my $n = shift; return qq{<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">$ICON{$n}</svg>}; }

my @REIHENFOLGE = map { @{ $_->[1] } } @GRUPPEN;
my %SEITE = map { $_->[0] => $_ } @REIHENFOLGE;

sub lies {
  my $datei = shift;
  open my $fh, "<:encoding(UTF-8)", $datei or die "Kann $datei nicht lesen: $!";
  local $/; my $t = <$fh>; close $fh; return $t;
}

sub parse {
  my $t = shift;
  my %m;
  if ($t =~ s/\A\s*<!--(.*?)-->\s*//s) {
    for my $z (split /\n/, $1) { $m{lc $1} = $2 if $z =~ /^\s*([\w-]+)\s*:\s*(.*?)\s*$/; }
  }
  return (\%m, $t);
}

sub navigation {
  my $aktiv = shift;
  my $h = qq{<a class="btn btn-primary nav-home" href="index.html">← Zur Startseite</a>\n};
  for my $g (@GRUPPEN) {
    $h .= qq{      <div class="nav-group"><h3>$g->[0]</h3><ul>\n};
    for my $s (@{ $g->[1] }) {
      my $cur = $s->[0] eq $aktiv ? ' aria-current="page"' : '';
      $h .= qq{        <li><a href="$s->[0].html"$cur>$s->[1]</a></li>\n};
    }
    $h .= qq{      </ul></div>\n};
  }
  return $h;
}

sub kacheln {
  my $h = "";
  for my $g (@GRUPPEN) {
    $h .= qq{<div class="topic-group">\n  <h3>$g->[0]</h3>\n  <ul class="tiles">\n};
    for my $s (@{ $g->[1] }) {
      my ($slug, $name, $hint, $ic) = @$s;
      $h .= qq{    <li><a class="tile" href="$slug.html"><span class="icon">} . icon($ic) . qq{</span><strong>$name</strong><small>$hint</small></a></li>\n};
    }
    $h .= qq{  </ul>\n</div>\n};
  }
  return $h;
}

sub galerie {
  my $block = shift;
  my $h = qq{<ul class="gallery" data-gallery>\n};
  for my $z (split /\n/, $block) {
    next unless $z =~ /\S/;
    my ($name, $alt) = map { s/^\s+|\s+$//gr } split /\|/, $z, 2;
    my $cls = $name =~ s/^\+// ? ' class="gallery-wide"' : '';
    $h .= qq{  <li$cls><button type="button" data-full="assets/img/gross/$name.webp" aria-label="Bild vergrößern: } . esc($alt) . qq{"><img src="assets/img/klein/$name.webp" alt="} . esc($alt) . qq{" width="720" height="540" loading="lazy" decoding="async"></button></li>\n};
  }
  return $h . "</ul>";
}

sub figur {
  my ($name, $text) = @_;
  return qq{<figure><img src="assets/img/gross/$name.webp" alt="} . esc($text) . qq{" loading="lazy" decoding="async"><figcaption>} . esc($text) . qq{</figcaption></figure>};
}

sub bildtag {
  my ($name, $alt, $extra) = @_;
  return qq{<img src="assets/img/gross/$name.webp" srcset="assets/img/klein/$name.webp 720w, assets/img/gross/$name.webp 1920w" sizes="100vw" alt="} . esc($alt) . qq{" $extra>};
}

# --------------------------------------------------------------------------
#  Seite zusammenbauen
# --------------------------------------------------------------------------
sub seite {
  my ($slug, $m, $inhalt) = @_;
  my $istStart = ($m->{layout} // "") eq "start";
  my $titel    = $istStart ? "Nordseetraum – Ferienwohnung in Burhave | Digitale Gästemappe" : "$m->{titel} | Nordseetraum";
  my $desc     = esc($m->{beschreibung} // "");
  my $ogbild   = $m->{bild} // "haus";

  # Platzhalter ersetzen
  $inhalt =~ s/\{\{KACHELN\}\}/kacheln()/ge;
  $inhalt =~ s/\{\{GALERIE(.*?)\}\}/galerie($1)/gse;
  $inhalt =~ s/\{\{BILD\s+([\w-]+)\s*\|\s*(.*?)\}\}/figur($1, $2)/ge;

  my $main;
  if ($istStart) {
    $main = $inhalt;
  } else {
    my $hero = $m->{bild}
      ? bildtag($m->{bild}, "", 'width="1920" height="1080" fetchpriority="high" decoding="async"')
      : "";
    my $heroStyle = $m->{bild} ? "" : ' style="min-height:0;background:var(--terra)"';
    my $unter = $m->{untertitel} ? "<p>" . esc($m->{untertitel}) . "</p>" : "";

    # Vor / Zurück
    my $pager = "";
    my ($i) = grep { $REIHENFOLGE[$_][0] eq $slug } 0 .. $#REIHENFOLGE;
    if (defined $i) {
      my $prev = $i > 0 ? $REIHENFOLGE[$i - 1] : undef;
      my $next = $i < $#REIHENFOLGE ? $REIHENFOLGE[$i + 1] : undef;
      $pager = qq{<nav class="pager" aria-label="Weitere Themen">};
      $pager .= qq{<a class="prev" href="$prev->[0].html"><small>← Zurück</small><strong>$prev->[1]</strong></a>} if $prev;
      $pager .= qq{<a class="next" href="$next->[0].html"><small>Weiter →</small><strong>$next->[1]</strong></a>} if $next;
      $pager .= qq{</nav>};
    }

    $main = <<"HTML";
<section class="page-hero"$heroStyle>
    $hero
    <div class="wrap">
      <nav class="breadcrumb" aria-label="Brotkrumen"><a href="index.html">Start</a> / <a href="index.html#themen">Gästemappe</a></nav>
      <h1>${\ esc($m->{titel})}</h1>
      $unter
    </div>
  </section>

  <div class="content-wrap">
    <article class="prose">
$inhalt
    </article>
    $pager
    <a class="back-link" href="index.html#themen">← Alle Themen im Überblick</a>
  </div>
HTML
  }

  my $nav = navigation($slug);
  my $jahr = (localtime)[5] + 1900;

  return <<"HTML";
<!doctype html>
<html lang="de">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${\ esc($titel)}</title>
  <meta name="description" content="$desc">
  <meta name="robots" content="noindex, nofollow">
  <meta name="theme-color" content="#b5553a">
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="Nordseetraum">
  <meta property="og:title" content="${\ esc($titel)}">
  <meta property="og:description" content="$desc">
  <meta property="og:image" content="assets/img/gross/$ogbild.webp">
  <link rel="icon" href="assets/img/favicon.svg" type="image/svg+xml">
  <link rel="stylesheet" href="assets/css/style.css">
  <script src="assets/js/main.js" defer></script>
</head>
<body>
  <a class="skip-link" href="#inhalt">Zum Inhalt springen</a>

  <header class="site-header">
    <div class="wrap">
      <a class="logo" href="index.html" aria-label="Nordseetraum – Startseite">$LOGO<span>Nordseetraum<small>Burhave · Nordsee</small></span></a>
      <button class="menu-toggle" type="button" aria-expanded="false" aria-controls="site-nav"><span class="bars"><i></i></span>Menü</button>
    </div>
  </header>

  <div class="nav-backdrop"></div>
  <nav class="site-nav" id="site-nav" aria-label="Hauptnavigation" aria-hidden="true">
    <div class="nav-head"><strong>Gästemappe</strong><button class="nav-close" type="button" aria-label="Menü schließen">&times;</button></div>
    <div class="nav-body">
      $nav
    </div>
  </nav>

  <main id="inhalt">
  $main
  </main>

  <footer class="site-footer">
    <div class="wrap">
      <div class="footer-grid">
        <div>
          <h2>Nordseetraum</h2>
          <address>Mellumring 42<br>26969 Butjadingen-Burhave</address>
        </div>
        <div>
          <h2>Kontakt</h2>
          <p><a href="mailto:nordsee\@kksysteme.de">nordsee\@kksysteme.de</a></p>
        </div>
        <div>
          <h2>Anbieter</h2>
          <address>André Kolbe<br>Lange Stegge 12<br>46342 Velen</address>
        </div>
      </div>
      <div class="footer-bottom">
        <span>© $jahr Nordseetraum</span>
        <nav aria-label="Rechtliches"><a href="impressum.html">Impressum</a><a href="datenschutz.html">Datenschutz</a></nav>
      </div>
    </div>
  </footer>
</body>
</html>
HTML
}

# --------------------------------------------------------------------------
#  Alle Seiten erzeugen
# --------------------------------------------------------------------------
my $anzahl = 0;
for my $datei (sort glob "src/seiten/*.html") {
  my ($slug) = $datei =~ m{([^/]+)\.html$};
  my ($meta, $inhalt) = parse(lies($datei));
  my $html = seite($slug, $meta, $inhalt);
  open my $out, ">:encoding(UTF-8)", "$slug.html" or die "Kann $slug.html nicht schreiben: $!";
  print $out $html;
  close $out;
  $anzahl++;
}
for my $s (@REIHENFOLGE) { warn "WARNUNG: src/seiten/$s->[0].html fehlt\n" unless -e "src/seiten/$s->[0].html"; }
print "$anzahl Seiten erzeugt.\n";
