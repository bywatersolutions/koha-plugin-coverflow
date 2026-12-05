package Koha::Plugin::Com::ByWaterSolutions::CoverFlow;

no warnings 'redefine';

## It's good practive to use Modern::Perl
use Modern::Perl;

## Required for all plugins
use base qw(Koha::Plugins::Base);
use Template;

# This block allows us to load external modules stored within the plugin itself
# In this case it's Template::Plugin::Filter::Minify::JavaScript/CSS and deps
# cpanm --local-lib=. -f Template::Plugin::Filter::Minify::CSS from asssets dir
BEGIN {
    use Config;
    use C4::Context;

    my $pluginsdir = C4::Context->config('pluginsdir');
    my @pluginsdir = ref($pluginsdir) eq 'ARRAY' ? @$pluginsdir : $pluginsdir;
    my $plugin_libs = '/Koha/Plugin/Com/ByWaterSolutions/CoverFlow/lib/perl5';

    foreach my $plugin_dir (@pluginsdir){
        my $local_libs = "$plugin_dir/$plugin_libs";
        unshift( @INC, $local_libs );
        unshift( @INC, "$local_libs/$Config{archname}" );
    }
}

## We will also need to include any Koha libraries we want to access
use C4::Context;
use C4::Members;
use C4::Auth;
use C4::Reports::Guided qw( execute_query );;
use MARC::Record;
use C4::Koha qw(GetNormalizedISBN);
#use Koha::Caches; FIXME not actually being used and causes error in some version
use JSON;
use Business::ISBN;
use JavaScript::Minifier qw(minify);
use Koha::DateUtils qw(dt_from_string);
use Koha::Template::Plugin::Koha;
use Koha::CoverImages;

#for retreving embedded local cover images
use MIME::Base64;
use GD;
use Koha::Caches;

use Mojo::UserAgent;

## Here we set our plugin version
our $VERSION = "{VERSION}";

## Here is our metadata, some keys are required, some are optional
our $metadata = {
    name            => 'CoverFlow plugin',
    author          => 'Kyle M Hall',
    description     => 'Convert a report into a coverflow style widget!',
    date_authored   => '2014-06-29',
    date_updated    => '2026-11-30',
    minimum_version => '26.05',
    maximum_version => undef,
    version         => $VERSION,
};

## This is the minimum code required for a plugin's 'new' method
## More can be added, but none should be removed
sub new {
    my ( $class, $args ) = @_;

    ## We need to add our metadata here so our base class can access it
    $args->{'metadata'} = $metadata;
    $args->{'metadata'}->{'class'} = $class;

    ## Here, we call the 'new' method for our base class
    ## This runs some additional magic and checking
    ## and returns our actual $self
    my $self = $class->SUPER::new($args);

    return $self;
}

## The existance of a 'tool' subroutine means the plugin is capable
## of running a tool. The difference between a tool and a report is
## primarily semantic, but in general any plugin that modifies the
## Koha database should be considered a tool
sub run_report {
    my ( $self, $args ) = @_;

    my $cgi = $self->{'cgi'};

    my $template = $self->get_template( { file => 'report.tt' } );

    my $json = get_report( { cgi => $cgi } );
    my $data = from_json($json);
    
    embed_local_covers($data) if $self->retrieve_data('embed_local_covers');

    my $no_image = $self->retrieve_data('custom_image');

    my $use_syndetics = $self->retrieve_data('use_syndetics') ? 1 : 0;

    my $syndetics_client_code =
        C4::Context->preference('SyndeticsClientCode')
    || q{};

    $template->param(
            'data'      => $data,
            coverlinks  => $self->retrieve_data('coverlinks'),
            showtitle   => $self->retrieve_data('showtitle'),
            size_limit  => $self->retrieve_data('size_limit'),
            title_limit => $self->retrieve_data('title_limit'),
            use_coce    => $self->retrieve_data('use_coce'),
            use_syndetics => $use_syndetics,
            syndetics_client_code => $syndetics_client_code,
            no_image    => $no_image,
            );

    print $cgi->header(
        {
            -type     => 'text/html',
            -charset  => 'UTF-8',
            -encoding => "UTF-8"
        }
    );
    print $template->output();
}

## If your tool is complicated enough to needs it's own setting/configuration
## you will want to add a 'configure' method to your plugin like so.
## Here I am throwing all the logic into the 'configure' method, but it could
## be split up like the 'report' method is.
sub configure {
    my ( $self, $args ) = @_;
    my $cgi = $self->{'cgi'};

    unless ( $cgi->param('save') ) {
        my $template = $self->get_template( { file => 'configure.tt' } );

        ## Grab the values we already have for our settings, if any exist
        $template->param(
                mapping => $self->retrieve_data('mapping'),
                coverlinks => $self->retrieve_data('coverlinks'),
                showtitle => $self->retrieve_data('showtitle'),
                custom_image => $self->retrieve_data('custom_image'),
                size_limit => $self->retrieve_data('size_limit'),
                title_limit => $self->retrieve_data('title_limit'),
                use_coce => $self->retrieve_data('use_coce'),
                use_syndetics          => $self->retrieve_data('use_syndetics'),
                syndetics_client_code  => C4::Context->preference('SyndeticsClientCode'),
                embed_local_covers => $self->retrieve_data('embed_local_covers'),
                );


        print $cgi->header(
            {
                -type     => 'text/html',
                -charset  => 'UTF-8',
                -encoding => "UTF-8"
            }
        );
        print $template->output();
    }
    else {
        my $coverlinks = $cgi->param('coverlinks') ? 1:0;
        my $use_coce = $cgi->param('use_coce') ? 1:0;
        my $use_syndetics = $cgi->param('use_syndetics') ? 1 : 0;
        my $embed_local_covers = $cgi->param('embed_local_covers') ? 1 : 0;
        my $showtitle = $cgi->param('showtitle') ? 1:0;
        my $custom_image = $cgi->param('custom_image') // "";

        my $error = q{};
        my $yaml  = $cgi->param('mapping');
        if ( defined $yaml && $yaml =~ /\S/ ) {
            $yaml  .= "\n\n";
            my $mapping;
            if ( C4::Context->preference('Version') ge '20.120000' ) {
                eval { $mapping = YAML::XS::Load($yaml); };
            } else {
                eval { $mapping = YAML::Load($yaml); };
            }
            $error = $@;
            if ($error) {
                my $template =
                  $self->get_template( { file => 'configure.tt' } );
                $template->param(
                    error   => $error,
                    mapping => $self->retrieve_data('mapping'),
                );
                print $cgi->header(
                    {
                        -type     => 'text/html',
                        -charset  => 'UTF-8',
                        -encoding => "UTF-8"
                    }
                );
                print $template->output();
            } else {
                $self->update_coverflow_js($mapping, $custom_image);
            }
        } else {
            $self->update_coverflow_js("", "");
        }
        $self->store_data(
            {
                mapping            => $cgi->param('mapping') // " ",
                coverlinks         => $coverlinks,
                showtitle          => $showtitle,
                custom_image       => $custom_image,
                size_limit         => $cgi->param('size_limit') // undef,
                title_limit        => $cgi->param('title_limit') // undef,
                last_configured_by => C4::Context->userenv->{'number'},
                use_coce => $use_coce,
                use_syndetics      => $use_syndetics,
                embed_local_covers => $embed_local_covers,
            }
        );
        $self->go_home();
    }
}

## This is the 'install' method. Any database tables or other setup that should
## be done when the plugin if first installed should be executed in this method.
## The installation method should always return true if the installation succeeded
## or false if it failed.
sub install() {
    my ( $self, $args ) = @_;

    return 1;
}

sub upgrade {
    my ( $self, $args ) = @_;

    my $dt = dt_from_string();
    $self->store_data( { last_upgraded => $dt->ymd('-') . ' ' . $dt->hms(':') } );
    my $opacuserjs = C4::Context->preference('opacuserjs');
    my $orig_oujs = $opacuserjs;
    $opacuserjs =~ s/\/\* JS for Koha CoverFlow Plugin.*End of JS for Koha CoverFlow Plugin \*\///gs;
    C4::Context->set_preference( 'opacuserjs', $opacuserjs ) if $opacuserjs ne $orig_oujs;

    my $opacusercss = C4::Context->preference('opacusercss');
    my $orig_oucss = $opacusercss;
    $opacusercss =~ s/\/\* CSS for Koha CoverFlow Plugin.*End of CSS for Koha CoverFlow Plugin \*\///gs;
    C4::Context->set_preference( 'opacusercss', $opacusercss ) if $opacusercss ne $orig_oucss;

    my $mapping = $self->retrieve_data('mapping');
    my $custom_image = $self->retrieve_data('custom_image');
    if ( C4::Context->preference('Version') ge '20.120000' ) {
        eval { $mapping = YAML::XS::Load($mapping); };
    } else {
        eval { $mapping = YAML::Load($mapping); };
    }
    $self->update_coverflow_js( $mapping, $custom_image );

    return 1;

}

## This method will be run just before the plugin files are deleted
## when a plugin is uninstalled. It is good practice to clean up
## after ourselves!
sub uninstall() {
    my ( $self, $args ) = @_;
}

sub get_report {
    my ($params) = @_;

    my $report_id   = $params->{'id'};
    my $report_name = $params->{'name'};
    my $sql_params  = $params->{'sql_params'};
    my @sql_params;

    my $cgi = $params->{'cgi'};
    if ($cgi) {
        $report_id   ||= $cgi->param('id');
        $report_name ||= $cgi->param('name');
        @sql_params  = $cgi->multi_param('sql_params');
    }

    my $report_rec;
    if ( C4::Context->preference('Version') ge '18.110000' ) {
        require Koha::Reports;
        $report_rec = Koha::Reports->search(
            $report_name ? { 'name' => $report_name } : { 'id' => $report_id } );
        $report_rec = $report_rec->next->unblessed if $report_rec;
    } else {
        $report_rec = get_saved_report(
            $report_name ? { 'name' => $report_name } : { 'id' => $report_id } );
    }
    if ( !$report_rec ) { die "There is no such report.\n"; }

    #die "Sorry this report is not public\n" unless $report_rec->{public};

     $sql_params ||= \@sql_params;
     my $cache;#        = Koha::Caches->get_instance();
     my $cache_active;# = $cache->is_cache_active;
     my ( $cache_key, $json_text );
#    if ($cache_active) {
#        $cache_key =
#            "opac:report:"
#          . ( $report_name ? "name:$report_name" : "id:$report_id" )
#          . join( '-', @sql_params );
#        $json_text = $cache->get_from_cache($cache_key);
#    }

    unless ($json_text) {
        my $offset = 0;
        my $limit  = C4::Context->preference("SvcMaxReportRows") || 10;
        my $sql    = $report_rec->{savedsql};

        # convert SQL parameters to placeholders
        $sql =~ s/(<<.*?>>)/\?/g;

        my ( $sth, $errors );
        if ( C4::Context->preference('Version') ge '21.110500' ) {
            ( $sth, $errors ) = execute_query({
                sql => $sql,
                offset => $offset,
                limit => $limit,
                sql_params => $sql_params
            });
        } else {
            ( $sth, $errors ) = execute_query( $sql, $offset, $limit, $sql_params );
        }
        if ($sth) {
            my $lines;
            $lines = $sth->fetchall_arrayref( {} );
            foreach my $line ( @{$lines} ) {
                $line->{isbn} = GetNormalizedISBN( $line->{isbn} )
                    if defined $line->{isbn} && $line->{isbn} ne q{};

                $line->{upc} = q{}
                    unless defined $line->{upc};

                $line->{oclc} = q{}
                    unless defined $line->{oclc};

                # Syndetics expects the numeric OCLC identifier without a prefix.
                    $line->{oclc} =~ s/^\s*\(OCoLC\)\s*//i;
                    $line->{oclc} =~ s/^\s*oc[mn]?\s*//i;
                    $line->{oclc} =~ s/\D//g;
                }

            $json_text = to_json($lines);

#            if ($cache_active) {
#                $cache->set_in_cache( $cache_key, $json_text,
#                    { expiry => $report_rec->{cache_expiry} } );
#            }
        }
        else {
            $json_text = to_json($errors);
        }
    }

    return $json_text;
}

sub opac_js {
    my ( $self ) = @_;
    my $coverflow_js = $self->retrieve_data('coverflow_js');
    my $n = _csp_nonce_attr();
    return qq{
        <script src="/api/v1/contrib/coverflow/static/jquery-flipster/jquery.flipster.min.js"></script>
        <script$n>$coverflow_js</script>
    };
}

sub opac_head {
    my ( $self ) = @_;
    my $n = _csp_nonce_attr();

    return q|
<link id='flipster-css' href='/api/v1/contrib/coverflow/static/jquery-flipster/jquery.flipster.min.css' type='text/css' rel='stylesheet' />
| . qq|<style$n>| . q|
    /* CSS for Koha CoverFlow Plugin 
       This CSS was added automatically by installing the CoverFlow plugin
       Please do not modify */
    .coverflow {
        height:160px;
        margin-left:25px;
        width:850px;
    }

    .coverflow img,.coverflow .item {
        -moz-border-radius:10px;
        -moz-box-shadow:0 5px 5px #777;
        -o-border-radius:10px;
        -webkit-border-radius:10px;
        -webkit-box-shadow:0 5px 5px #777;
        border-radius:10px;
        box-shadow:0 5px 5px #777;
        height:100%;
        width:100%;
    }

    .itemTitle {
        padding-top:30px;
    }

    .coverflow .selectedItem {
        -moz-box-shadow:0 4px 10px #0071BC;
        -webkit-box-shadow:0 4px 10px #0071BC;
        border:1px solid #0071BC;
        box-shadow:0 4px 10px #0071BC;
    }
    .coverflow-loading {
        position: relative;
        min-height: 200px;
    }
    .coverflow-loader {
        position: absolute;
        inset: 0;
        display: flex;
        align-items: center;
        justify-content: center;
    }
    .coverflow-covers {
        opacity: 0;
        transition: opacity .3s ease;
    }
    .coverflow-covers.coverflow-ready {
        opacity: 1;
    }
    .cf-nocover {
        position: relative;
        display: flex;
        flex-direction: column;
        justify-content: center;
        gap: .6em;
        box-sizing: border-box;
        height: 180px;
        aspect-ratio: 2 / 3;
        padding: 14% 10% 14% 18%;
        overflow: hidden;
        background: linear-gradient(135deg,
            hsl(var(--cf-hue, 210) 45% 40%),
            hsl(var(--cf-hue, 210) 50% 22%));
        color: #fff;
        font: 600 .8rem/1.25 Georgia, "Times New Roman", serif;
        text-align: center;
    }
    .cf-nocover[hidden] { display: none; }
    .cf-nocover::before {               /* spine */
        content: "";
        position: absolute;
        inset: 0 auto 0 0;
        width: 9%;
        background: rgba(0, 0, 0, .28);
        box-shadow: 1px 0 0 rgba(255, 255, 255, .18);
    }
    .cf-nocover::after {
        content: "";
        position: absolute;
        inset: 7% 7% 7% 15%;
        border: 1px solid rgba(255, 255, 255, .35);
        pointer-events: none;
    }
    .cf-nocover__author {
        font: italic 400 .7rem/1.2 Georgia, serif;
        opacity: .85;
    }
    .koha-coverflow li img,
    .koha-coverflow li .cf-nocover {
        display: block;
        margin: 0 auto;
    }
    .koha-coverflow li .cf-nocover[hidden] {
        display: none;
    }
    /* End of CSS for Koha CoverFlow Plugin */
</style>
    |;
}

sub update_coverflow_js {
    my ($self, $mapping, $custom_image) = @_;

    my $pluginsdir = C4::Context->config('pluginsdir');
    my @pluginsdir = ref($pluginsdir) eq 'ARRAY' ? @$pluginsdir : $pluginsdir;
    my @plugindirs;
    foreach my $plugindir ( @pluginsdir ){
            $plugindir .= "/Koha/Plugin/Com/ByWaterSolutions/CoverFlow";
            push @plugindirs, $plugindir
    }
    my $template = Template->new({
        INCLUDE_PATH => \@plugindirs
    });

    foreach my $setting ( @{$mapping} ) {
        $setting->{options_json} = JSON->new->canonical->encode( $setting->{options} || {} );
        foreach my $param ( @{ $setting->{params} } ) {
            push @{ $setting->{sql_params} }, "sql_params=$param";
        }
    }

    my $coverflow_js;
    $template->process('opacuserjs.tt',{ mapping => $mapping, custom_image => $custom_image}, \$coverflow_js);
    $coverflow_js = minify( input => $coverflow_js );
    $self->store_data({ coverflow_js => $coverflow_js });

}

sub api_routes {
    my ( $self, $args ) = @_;

    my $spec_str = $self->mbf_read('openapi.json');
    my $spec     = decode_json($spec_str);

    return $spec;
}

sub static_routes {
    my ( $self, $args ) = @_;

    my $spec_str = $self->mbf_read('staticapi.json');
    my $spec     = decode_json($spec_str);

    return $spec;
}

sub api_namespace {
    my ($self) = @_;

    return 'coverflow';
}

sub _csp_nonce_attr {
    my $nonce = Koha::Template::Plugin::Koha->can('CSPNonce')
        ? Koha::Template::Plugin::Koha->CSPNonce
        : undef;
    return $nonce ? qq{ nonce="$nonce"} : q{};
}

sub _cover_data_uri {
    my ($image) = @_;
    GD::Image->trueColor(1);
    my $gd   = GD::Image->new( $image->thumbnail );
    my $jpeg = $gd ? $gd->jpeg(75) : undef;
    return $jpeg
        ? 'data:image/jpeg;base64,' . MIME::Base64::encode_base64( $jpeg, '' )
        : 'data:' . ( $image->mimetype || 'image/png' ) . ';base64,'
          . MIME::Base64::encode_base64( $image->thumbnail, '' );
}

sub embed_local_covers {
    my ($data) = @_;
    return unless ref $data eq 'ARRAY';
    
    # get the local cover rows from the report
    my @rows = grep { $_->{localcover} && $_->{biblionumber} } @$data;
    return unless @rows;

    # if we dont use OPACLocalCoverImages we can bail on this whole thing 
    unless ( C4::Context->preference('OPACLocalCoverImages') ) {
        delete $_->{localcover} for @rows;
        return;
    }

    # open the cache
    my $cache = Koha::Caches->get_instance;
    my $active = $cache && $cache->is_cache_active;

    # find the correct cover image for each record
    my %first;
    my $ids = Koha::CoverImages->search(
        { biblionumber => [ map { $_->{biblionumber} } @rows ] },
        { order_by => 'imagenumber', columns => [qw( imagenumber biblionumber )] }
    );

    # if there are several covers; keep only the first one. Just like opac-image.pl does
    while ( my $i = $ids->next ) { $first{ $i->biblionumber } //= $i->imagenumber }

    # use the cached covers, store the ones not cached in @miss
    my ( %src, @miss );
    for my $bn ( keys %first ) {
        my $hit = $active ? $cache->get_from_cache("coverflow:img:v1:$first{$bn}") : undef;
        $hit ? ( $src{$bn} = $hit ) : push @miss, $first{$bn};
    }

    # cover that were not cached can be cached now 
    if (@miss) {
        my $imgs = Koha::CoverImages->search(
            { imagenumber => \@miss },
            { columns => [qw( imagenumber biblionumber mimetype thumbnail )] }
        );
        while ( my $img = $imgs->next ) {
            my $uri = _cover_data_uri($img);
            $src{ $img->biblionumber } = $uri;
            $cache->set_in_cache( 'coverflow:img:v1:' . $img->imagenumber, $uri, { expiry => 86400 } )
                if $active;
        }
    }
    
    # give each row an  embedded cover, if there's no image, fall back to the ISBN cover
    for my $line (@rows) {
        my $s = $src{ $line->{biblionumber} };
        $s ? ( $line->{localcover_src} = $s ) : delete $line->{localcover};
    }
}

sub embed_coce_covers {
    my ($data) = @_;
    return unless ref $data eq 'ARRAY';

    # coverflow should be configured exatly how the OPAC Coce prefs are 
    my $host      = C4::Context->preference('CoceHost')      or return;
    my $providers = C4::Context->preference('CoceProviders') or return;
    
    # get the rows that will need a Coce cover
    my @rows = grep { $_->{isbn} && !$_->{localcover} } @$data;
    return unless @rows;

    # cache coce URLs in memcached
    my $cache  = Koha::Caches->get_instance;
    my $active = $cache && $cache->is_cache_active;

    # if we change CoceProviders start a fresh cache
    my $key = sub { "coverflow:coce:v1:$providers:$_[0]" };

    # first look for cached ISBNs, stored the rest in @miss
    my ( %src, @miss, %seen );
    for my $isbn ( grep { !$seen{$_}++ } map { $_->{isbn} } @rows ) {
        my $hit = $active ? $cache->get_from_cache( $key->($isbn) ) : undef;
        if ( defined $hit ) {
            $src{$isbn} = $hit if $hit ne '';
        }
        else {
            push @miss, $isbn;
        }
    }

    # we need to retreive the ISBN's not caached
    if (@miss) {
        my $ua  = Mojo::UserAgent->new( request_timeout => 5 );
        my $res = eval {
            $ua->get( "$host/cover" => form => {
                id       => join( ',', @miss ),
                provider => $providers,
            } )->result;
        };

        # only cache success, cache for one week ( 7 * 86400 : 6 * 3600 )
        if ( $res && $res->is_success ) {
            my $urls = eval { $res->json };
            if ( ref $urls eq 'HASH' ) {
                for my $isbn (@miss) {
                    my $url = $urls->{$isbn};
                    $src{$isbn} = $url if $url;
                    $cache->set_in_cache(
                        $key->($isbn),
                        $url || '',
                        { expiry => $url ? 7 * 86400 : 6 * 3600 }
                    ) if $active;
                }
            }
        }
    }
    
    #give each row a cover
    for my $line (@rows) {
        my $url = $src{ $line->{isbn} } or next;
        $line->{coce_src} = $url;
    }
}

1;
