#!/usr/bin/env perl
use strict;
use warnings;
use utf8;
use open ':std', ':encoding(UTF-8)';

use JSON::PP qw(decode_json);
use List::Util qw(first);

sub words {
    my ($str) = @_;
    return () unless defined $str;
    my @parts = split /[ \t\n\r\f]+/, $str;
    return grep { length $_ } @parts;
}

sub title_case {
    my ($str) = @_;
    my @titled = map { ucfirst($_) } words(lc($str));
    return join ' ', @titled;
}

sub replace_placeholder {
    my ($template, $value) = @_;
    my $out = $template;
    $out =~ s/\{\}/$value/g;
    return $out;
}

sub set_exit {
    my ($exits, $direction, $destination) = @_;
    my $found = 0;
    my @updated = map {
        my ($key, $target) = @$_;
        if ($key eq $direction) {
            $found = 1;
            [ $key, $destination ];
        } else {
            [ $key, $target ];
        }
    } @$exits;

    push @updated, [ $direction, $destination ] unless $found;
    return \@updated;
}

sub update_room {
    my ($world, $room_name, $updater) = @_;
    return unless exists $world->{$room_name};
    $world->{$room_name} = $updater->($world->{$room_name});
}

sub remove_first {
    my ($target, $list) = @_;
    my $removed = 0;
    my @result;
    for my $item (@$list) {
        if (!$removed && $item eq $target) {
            $removed = 1;
        } else {
            push @result, $item;
        }
    }
    return \@result;
}

sub has_item {
    my ($list, $target) = @_;
    return defined(first { $_ eq $target } @$list) ? 1 : 0;
}

sub current_room {
    my ($state) = @_;
    return $state->{world}{ $state->{current_room} };
}

sub say_msg {
    my ($state, $key, $value) = @_;
    $value //= '';
    my $template = $state->{messages}{$key} // '';
    print replace_placeholder($template, $value), "\n";
}

sub show_room {
    my ($state) = @_;
    my $room = current_room($state);
    my $divider = '-' x 50;

    print "$divider\n";
    say_msg($state, 'location', $state->{current_room});
    print "$room->{description}\n";

    if (@{ $room->{exits} }) {
        my $exits_str = join ', ', map { $_->[0] } @{ $room->{exits} };
        say_msg($state, 'exits', $exits_str);
    }

    if (@{ $room->{items} }) {
        my $items_str = join ', ', @{ $room->{items} };
        say_msg($state, 'items', $items_str);
    }

    print "$divider\n";
}

sub win {
    my ($state) = @_;
    if ($state->{current_room} eq $state->{treasure_room}) {
        say_msg($state, 'game_over', '');
        say_msg($state, 'win', '');
        $state->{active} = 0;
    }
    return $state;
}

sub move_player {
    my ($direction, $state) = @_;
    my $room = current_room($state);

    if ($state->{current_room} eq 'Entrance Hall' && $direction eq 'east') {
        if (has_item($state->{inventory}, 'Old Key')) {
            say_msg($state, 'door_opens', '');
            $state->{current_room} = 'Storage Room';
            update_room($state->{world}, 'Entrance Hall', sub {
                my ($r) = @_;
                $r->{exits} = set_exit($r->{exits}, 'east', 'Storage Room');
                return $r;
            });
            return $state;
        } else {
            say_msg($state, 'door_sealed', '');
            return $state;
        }
    } elsif (
        $state->{current_room} eq 'Storage Room'
        && has_item($state->{inventory}, 'Machete')
        && has_item($state->{inventory}, 'Old Key')
        && !(defined first { $_->[0] eq 'Treasure Chamber' } @{ $room->{exits} })
    ) {
        say_msg($state, 'chest_opens', '');
        update_room($state->{world}, 'Storage Room', sub {
            my ($r) = @_;
            $r->{exits} = set_exit($r->{exits}, 'east', 'Treasure Chamber');
            return $r;
        });

        if ($direction eq 'east') {
            $state->{current_room} = 'Treasure Chamber';
            return win($state);
        } else {
            say_msg($state, 'path_open', '');
            return $state;
        }
    } else {
        my $match = first { $_->[0] eq $direction } @{ $room->{exits} };
        if ($match) {
            $state->{current_room} = $match->[1];
            return win($state);
        } else {
            say_msg($state, 'cannot_go', $direction);
            return $state;
        }
    }
}

sub get_item {
    my ($name, $state) = @_;
    my $item = title_case($name);
    my $room = current_room($state);

    if (has_item($room->{items}, $item)) {
        say_msg($state, 'picked_up', $item);
        push @{ $state->{inventory} }, $item;
        update_room($state->{world}, $state->{current_room}, sub {
            my ($r) = @_;
            $r->{items} = remove_first($item, $r->{items});
            return $r;
        });
    } else {
        say_msg($state, 'no_item', $item);
    }
    return $state;
}

sub drop_item {
    my ($name, $state) = @_;
    my $item = title_case($name);

    if (has_item($state->{inventory}, $item)) {
        say_msg($state, 'dropped', $item);
        $state->{inventory} = remove_first($item, $state->{inventory});
        update_room($state->{world}, $state->{current_room}, sub {
            my ($r) = @_;
            push @{ $r->{items} }, $item;
            return $r;
        });
    } else {
        say_msg($state, 'not_carrying', $item);
    }
    return $state;
}

sub show_inventory {
    my ($state) = @_;
    if (!@{ $state->{inventory} }) {
        say_msg($state, 'inventory_empty', '');
    } else {
        say_msg($state, 'inventory', join(', ', @{ $state->{inventory} }));
    }
}

sub process_command {
    my ($command, $state) = @_;
    my @parts = map { lc($_) } words($command);
    return $state unless @parts;

    my $verb = $parts[0];

    if ($verb eq 'quit' || $verb eq 'exit') {
        say_msg($state, 'quit', '');
        $state->{active} = 0;
        return $state;
    } elsif ($verb eq 'go') {
        if (@parts >= 2) {
            return move_player($parts[1], $state);
        } else {
            say_msg($state, 'go_where', '');
            return $state;
        }
    } elsif ($verb eq 'get' || $verb eq 'take') {
        if (@parts == 1) {
            say_msg($state, 'get_what', '');
            return $state;
        } else {
            my $item_name = join ' ', @parts[1 .. $#parts];
            return get_item($item_name, $state);
        }
    } elsif ($verb eq 'drop') {
        if (@parts == 1) {
            say_msg($state, 'drop_what', '');
            return $state;
        } else {
            my $item_name = join ' ', @parts[1 .. $#parts];
            return drop_item($item_name, $state);
        }
    } elsif ($verb eq 'look') {
        show_room($state);
        return $state;
    } elsif ($verb eq 'inventory' || $verb eq 'i') {
        show_inventory($state);
        return $state;
    } elsif ($verb eq 'help') {
        say_msg($state, 'help', '');
        return $state;
    } else {
        say_msg($state, 'unknown', $command);
        return $state;
    }
}

sub run_loop {
    my ($state) = @_;
    while ($state->{active} && $state->{current_room} ne $state->{treasure_room}) {
        show_room($state);
        print($state->{messages}{'prompt'} // '');
        STDOUT->flush();

        my $input = <STDIN>;
        last unless defined $input;

        $input =~ s/^\s+|\s+$//g;
        $state = process_command($input, $state);
    }
}

sub load_game {
    my ($path) = @_;
    $path //= 'data.json';

    open my $fh, '<:encoding(UTF-8)', $path or die "Failed to open $path: $!\n";
    local $/;
    my $raw = <$fh>;
    close $fh;

    my $data = decode_json($raw);

    my %messages = %{ $data->{messages} // {} };
    my %world;

    for my $room_name (keys %{ $data->{rooms} // {} }) {
        my $r = $data->{rooms}{$room_name};
        my $exits_hash = $r->{exits} // {};
        my @exits = map { [ $_, $exits_hash->{$_} ] } keys %$exits_hash;
        my @items = @{ $r->{items} // [] };

        $world{$room_name} = {
            description => $r->{description} // '',
            exits       => \@exits,
            items       => \@items,
        };
    }

    return {
        current_room  => $data->{start} // '',
        inventory     => [],
        world         => \%world,
        messages      => \%messages,
        treasure_room => $data->{treasure_room} // '',
        active        => 1,
    };
}

sub main {
    my $state = load_game('data.json');
    say_msg($state, 'welcome', '');
    say_msg($state, 'goal', '');
    run_loop($state);
}

main();