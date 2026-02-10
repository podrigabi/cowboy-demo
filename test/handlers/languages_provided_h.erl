%% This module tests language content negotiation.

-module(languages_provided_h).

-export([init/2]).
-export([content_types_provided/2]).
-export([languages_provided/2]).
-export([get_text_plain/2]).

init(Req, Opts) ->
	{cowboy_rest, Req, Opts}.

content_types_provided(Req, State) ->
	{[{{<<"text">>, <<"plain">>, []}, get_text_plain}], Req, State}.

languages_provided(#{qs := <<"empty">>}, _) ->
	%% Return empty list to trigger 406 Not Acceptable
	no_call;
languages_provided(Req, State) ->
	%% Provide English, French, and German
	{[<<"en">>, <<"fr">>, <<"de">>], Req, State}.

get_text_plain(Req, State) ->
	%% Return different content based on negotiated language
	Language = maps:get(language, Req, <<"en">>),
	Body = case Language of
		<<"en">> -> <<"Hello!">>;
		<<"fr">> -> <<"Bonjour!">>;
		<<"de">> -> <<"Guten Tag!">>;
		_ -> <<"Hello!">>
	end,
	{Body, Req, State}.
