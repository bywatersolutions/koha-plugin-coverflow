#!/usr/bin/perl

use strict;
use warnings;

use Test::More;
use FindBin qw($Bin);
use File::Spec;
use File::Temp qw(tempfile);
use IPC::Open3 qw(open3);
use Symbol qw(gensym);
use Template;

use lib "$Bin/../Koha/Plugin/Com/ByWaterSolutions/CoverFlow/lib/perl5";
use JavaScript::Minifier qw(minify);

# Run with: prove -v t/01-opacuserjs.t
# Requires Template Toolkit and Node.js; no running Koha instance is needed.
my ($node) = grep { -f $_ && -x _ }
    map { File::Spec->catfile($_, 'node') } File::Spec->path;
plan skip_all => 'Node.js is required to check generated JavaScript' unless $node;

my $template = Template->new({
    INCLUDE_PATH => "$Bin/../Koha/Plugin/Com/ByWaterSolutions/CoverFlow",
});

my @cases = (
    ['no mappings', []],
    ['eager loading', [{ id => 42, selector => '#coverflow', options_json => '{}' }]],
    ['lazy loading', [{ id => 42, selector => '#coverflow', options_json => '{}', lazy => 1 }]],
    ['multiple mappings and report parameters', [
        { id => 42, selector => '#first', options_json => '{"style":"coverflow"}', sql_params => ['sql_params=BRANCHA'] },
        { id => 43, selector => '#second', options_json => '{"style":"flat"}', lazy => 1 },
    ], '/custom-cover.png'],
);

for my $case (@cases) {
    my ($name, $mapping, $custom_image) = @$case;
    subtest $name => sub {
        my $javascript;
        $template->process('opacuserjs.tt', {
            mapping => $mapping, custom_image => $custom_image,
        }, \$javascript) or BAIL_OUT($template->error);

        # Check both the full template output and the form stored by the plugin.
        for my $variant (['rendered', $javascript], ['minified', minify(input => $javascript)]) {
            my ($label, $source) = @$variant;
            my ($file, $filename) = tempfile(SUFFIX => '.js', UNLINK => 1);
            print {$file} $source;
            close $file or die "Cannot close $filename: $!";

            my $error = gensym;
            my $pid = open3(my $input, my $output, $error, $node, '--check', $filename);
            close $input;
            my $diagnostic = do { local $/; <$error> } // '';
            close $error;
            close $output;
            waitpid($pid, 0);
            is($?, 0, "$label JavaScript parses") or diag($diagnostic);
        }
    };
}

done_testing();
