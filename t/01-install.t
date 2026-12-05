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
use FindBin qw($Bin);
use lib "$Bin/..", '/kohadevbox/koha/';
use C4::Context;
use Koha::Plugins;
use Koha::Plugin::Com::ByWaterSolutions::CoverFlow;

my $class = 'Koha::Plugin::Com::ByWaterSolutions::CoverFlow';
my $dbh   = C4::Context->dbh;

# Read the installation state before GetPlugins can instantiate the plugin.
my $data = $dbh->selectall_hashref(
    'SELECT plugin_key, plugin_value FROM plugin_data WHERE plugin_class = ?',
    'plugin_key', undef, $class
);

ok( $data->{__INSTALLED__}->{plugin_value}, 'The KPZ was installed by Koha' );
is( $data->{__INSTALLED_VERSION__}->{plugin_value},
    $Koha::Plugin::Com::ByWaterSolutions::CoverFlow::VERSION,
    'Installed version matches the packaged module' );

my @plugins = grep { ref($_) eq $class } Koha::Plugins->new->GetPlugins( { all => 1 } );
is( scalar @plugins, 1, 'Koha discovers the installed plugin' );

done_testing();
