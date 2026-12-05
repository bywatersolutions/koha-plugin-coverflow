#!/usr/bin/perl

# This file is part of Koha.
#
# Koha is free software; you can redistribute it and/or modify it
# under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 3 of the License, or
# (at your option) any later version.
#
# Koha is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
# You should have received a copy of the GNU General Public License
# along with Koha; if not, see <http://www.gnu.org/licenses>.

use Modern::Perl;
use Test::More;
use Cwd qw(abs_path);
use FindBin qw($Bin);
use File::Find;
use File::Spec;

my $lib = abs_path("$Bin/..");
unshift @INC, $lib, '/kohadevbox/koha/',
    '/kohadevbox/koha/misc/translator/', '/kohadevbox/koha/t/lib/';

my @modules;
find(
    {
        no_chdir => 1,
        wanted   => sub {
            # Vendored modules are loaded through the plugin's own library path.
            if ( -d $_ && /\/lib$/ ) {
                $File::Find::prune = 1;
                return;
            }
            return unless -f $_ && /[.]pm$/;
            my $file = File::Spec->abs2rel( $_, $lib );
            push @modules, $file;
        },
    },
    "$lib/Koha"
);

BAIL_OUT('No plugin modules found') unless @modules;
for my $file ( sort @modules ) {
    my $module = $file;
    $module =~ s/[.]pm$//;
    $module =~ s{/}{::}g;
    use_ok($module) || BAIL_OUT("Could not load $module");
    is( abs_path( $INC{$file} ), "$lib/$file", "Loaded $module from the test package" );
}

done_testing();
