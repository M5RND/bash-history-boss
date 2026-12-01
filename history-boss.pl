#!/usr/bin/env perl
#┌────────────────────────────────┐
#│ Copyright © 2026 M5RND         │
#│ MIT License · github.com/M5RND │
#└────────────────────────────────┘
use v5.36;
#----------------------------------
# DEV-HINT | Assumed Perl Featuring
#----------------------------------
# signatures, strictures
# Least match: v5.36
#----------------------------------
package App::HistoryBoss;

use File::Basename;
use open qw/:encoding(UTF-8)/;
use List::Util qw/any/;

our $VERSION = '0.10';

use constant {
   DEFAULT_HISTORY_PATH => $ENV{HOME}.'/.bash_history'
};

sub cmd_vacuumize ($history_file, $verbose) {
   my $fh;

   #--- READS HISTORY FILE -----------------------
   die("File path not found: $history_file"."\n")
      unless -f $history_file;  # Ensure file exists

   open($fh, '<', $history_file)
      || die("Could not open file: $history_file : $!");

   my @lines = <$fh>; close($fh);
   chomp @lines;
   #----------------------------------------------

   my $initial_size = scalar @lines;
   if ($verbose) { say("in:  $_") for @lines; }
   @lines = _array_reverse_dedup(\@lines);

   #--- WRITES HISTORY VAC-FILE ------------------
   my $vac_history_file = $history_file . '.vac';

   die("File path already taken: $vac_history_file"."\n")
      if -e $vac_history_file;  # Generic path test

   open($fh, '>', $vac_history_file)
      || die("Could not open file: $vac_history_file : $!");

   for my $line (@lines) {
      say "out: $line" if $verbose;
      print $fh "$line\n";
   }
   close($fh);
   #----------------------------------------------

   say( "\n", '-' x 40 );
   say( 'Current    history size: ', $initial_size );
   say( 'Vacuumized history size: ', scalar @lines );
}

sub _array_reverse_dedup ($aref) {
   my %duplicates = ();
   return reverse
          grep { not $duplicates{$_}++ }
          reverse($aref->@*);
}

sub print_usage {
   my $prog_name = basename($0);

   print <<~END;

   HistoryBoss - Bash History Vacuumizer

   Usage: $prog_name <COMMAND> [OPTIONS] [FILE]

   Commands:
     vac             Deduplicate bash history file,
                     preserving most recent lines.
                     Original file stays untouched,
                     it saves *.vac copy alongside.

   Global Options:
     -h, --help      Show this help message.
     -v, --verbose   Output extra details.

   END
}

sub run ($args) {
   my $opt_help    = any { /^(?:-h|--help)$/    } $args->@*;
   my $opt_verbose = any { /^(?:-v|--verbose)$/ } $args->@*;
   my $command = shift $args->@*;
   my $maybe_path = pop $args->@*;

   if ($opt_help || !defined($command)) {
      $command = 'usage';
   }

   if ($command eq 'vac') {
      my $has_path = defined($maybe_path) && -f $maybe_path;
      my $history_file = $has_path ? $maybe_path : DEFAULT_HISTORY_PATH;
      cmd_vacuumize($history_file, $opt_verbose);
      exit(0);
   }

   print_usage;
   exit(0);
}

1;

App::HistoryBoss::run(\@ARGV);
