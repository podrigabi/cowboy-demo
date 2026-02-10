%% This module tests conditional request headers:
%% if-match, if-modified-since, and if-unmodified-since.
%%
%% It provides both generate_etag and last_modified callbacks
%% to test all conditional request scenarios.

-module(conditional_h).

-export([init/2]).
-export([content_types_provided/2]).
-export([generate_etag/2]).
-export([last_modified/2]).
-export([get_text_plain/2]).

init(Req, Opts) ->
	{cowboy_rest, Req, Opts}.

content_types_provided(Req, State) ->
	{[{{<<"text">>, <<"plain">>, []}, get_text_plain}], Req, State}.

get_text_plain(Req, State) ->
	{<<"This is REST!">>, Req, State}.

%% Returns a strong ETag that can be used for if-match testing.
generate_etag(Req, State) ->
	{{strong, <<"conditional-etag-value">>}, Req, State}.

%% Returns a fixed last-modified date for testing conditional requests.
%% The date is January 15, 2025 12:00:00 GMT.
last_modified(Req, State) ->
	{{{2025, 1, 15}, {12, 0, 0}}, Req, State}.
