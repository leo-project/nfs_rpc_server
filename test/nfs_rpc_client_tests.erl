%%======================================================================
%%
%% NFS RPC Server - Client Tests
%%
%% Copyright (c) 2019-2025 Lions Data, Ltd.
%%
%% This file is provided to you under the Apache License,
%% Version 2.0 (the "License"); you may not use this file
%% except in compliance with the License.  You may obtain
%% a copy of the License at
%%
%%   http://www.apache.org/licenses/LICENSE-2.0
%%
%% Unless required by applicable law or agreed to in writing,
%% software distributed under the License is distributed on an
%% "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
%% KIND, either express or implied.  See the License for the
%% specific language governing permissions and limitations
%% under the License.
%%
%%======================================================================
-module(nfs_rpc_client_tests).

-include_lib("eunit/include/eunit.hrl").

%%======================================================================
%% Test fixtures
%%======================================================================
-define(TEST_HOST, "127.0.0.1").
-define(TEST_PROGRAM, 100000).
-define(TEST_VERSION, 2).
-define(TEST_PORT, 65432).

%%======================================================================
%% Client error handling tests
%%======================================================================
%% Note: nfs_rpc_client uses gen_server:start_link which causes
%% the calling process to receive an exit signal on init failure.
%% We need to trap exits or use process_flag to handle these cases.

client_open_invalid_host_test() ->
    %% This test expects an error when connecting to an invalid host
    %% Set trap_exit to handle the linked process crash
    OldTrapExit = process_flag(trap_exit, true),
    Result = nfs_rpc_client:open("invalid.host.that.does.not.exist.example",
                                  ?TEST_PROGRAM, ?TEST_VERSION, tcp, 111),
    process_flag(trap_exit, OldTrapExit),
    %% Flush any EXIT messages
    receive {'EXIT', _, _} -> ok after 0 -> ok end,
    ?assertMatch({error, {getaddr, _}}, Result).

client_open_invalid_proto_test() ->
    %% This test expects an error for invalid protocol
    OldTrapExit = process_flag(trap_exit, true),
    Result = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION,
                                  invalid_proto, ?TEST_PORT),
    process_flag(trap_exit, OldTrapExit),
    receive {'EXIT', _, _} -> ok after 0 -> ok end,
    ?assertMatch({error, bad_proto}, Result).

%%======================================================================
%% Client with mock TCP server tests
%%======================================================================
client_tcp_test_() ->
    {setup,
     fun setup_tcp_server/0,
     fun cleanup_tcp_server/1,
     fun(Port) ->
             [
              {"Open and close client",
               fun() -> test_open_close(Port) end},
              {"Get/Set XID",
               fun() -> test_xid_operations(Port) end},
              {"Get/Set timeout",
               fun() -> test_timeout_operations(Port) end},
              {"Get/Set queue limit",
               fun() -> test_queue_limit_operations(Port) end},
              {"Get version",
               fun() -> test_get_version(Port) end},
              {"Get socket",
               fun() -> test_get_socket(Port) end},
              {"Get queue length",
               fun() -> test_get_queue_length(Port) end},
              {"Set auth null",
               fun() -> test_set_auth_null(Port) end},
              {"Set auth sys",
               fun() -> test_set_auth_sys(Port) end},
              {"Get stats",
               fun() -> test_get_stats(Port) end}
             ]
     end}.

setup_tcp_server() ->
    {ok, LSock} = gen_tcp:listen(0, [binary, {packet, sunrm}, {active, false},
                                     {reuseaddr, true}]),
    {ok, Port} = inet:port(LSock),
    %% Start acceptor process
    Self = self(),
    Pid = spawn_link(fun() -> tcp_acceptor(LSock, Self) end),
    receive
        {acceptor_ready, Pid} -> ok
    after 1000 ->
            error(acceptor_timeout)
    end,
    {Port, LSock, Pid}.

cleanup_tcp_server({_Port, LSock, Pid}) ->
    Pid ! stop,
    gen_tcp:close(LSock).

tcp_acceptor(LSock, Parent) ->
    Parent ! {acceptor_ready, self()},
    tcp_acceptor_loop(LSock).

tcp_acceptor_loop(LSock) ->
    case gen_tcp:accept(LSock, 100) of
        {ok, Sock} ->
            spawn(fun() -> tcp_handler(Sock) end),
            tcp_acceptor_loop(LSock);
        {error, timeout} ->
            receive
                stop -> ok
            after 0 ->
                    tcp_acceptor_loop(LSock)
            end;
        {error, closed} ->
            ok
    end.

tcp_handler(Sock) ->
    case gen_tcp:recv(Sock, 0, 5000) of
        {ok, _Data} ->
            %% Just close connection for now - we're testing client state management
            gen_tcp:close(Sock);
        {error, _} ->
            gen_tcp:close(Sock)
    end.

test_open_close({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    ?assert(is_pid(Clnt)),
    ?assertEqual(ok, nfs_rpc_client:close(Clnt)).

test_xid_operations({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    InitialXid = nfs_rpc_client:get_xid(Clnt),
    ?assert(is_integer(InitialXid)),
    ?assertEqual(ok, nfs_rpc_client:set_xid(Clnt, 12345)),
    ?assertEqual(12345, nfs_rpc_client:get_xid(Clnt)),
    nfs_rpc_client:close(Clnt).

test_timeout_operations({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    InitialTimeout = nfs_rpc_client:get_timeout(Clnt),
    ?assertEqual(60, InitialTimeout),  %% Default timeout is 60 seconds
    ?assertEqual(ok, nfs_rpc_client:set_timeout(Clnt, 30)),
    ?assertEqual(30, nfs_rpc_client:get_timeout(Clnt)),
    nfs_rpc_client:close(Clnt).

test_queue_limit_operations({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    InitialLimit = nfs_rpc_client:get_queue_limit(Clnt),
    ?assertEqual(100, InitialLimit),  %% Default limit is 100
    ?assertEqual(ok, nfs_rpc_client:set_queue_limit(Clnt, 200)),
    ?assertEqual(200, nfs_rpc_client:get_queue_limit(Clnt)),
    nfs_rpc_client:close(Clnt).

test_get_version({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    ?assertEqual(?TEST_VERSION, nfs_rpc_client:get_vers(Clnt)),
    nfs_rpc_client:close(Clnt).

test_get_socket({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    Socket = nfs_rpc_client:get_socket(Clnt),
    ?assert(is_port(Socket)),
    nfs_rpc_client:close(Clnt).

test_get_queue_length({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    ?assertEqual(0, nfs_rpc_client:get_queue_length(Clnt)),
    nfs_rpc_client:close(Clnt).

test_set_auth_null({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    ?assertEqual(ok, nfs_rpc_client:set_auth(Clnt, auth_null)),
    nfs_rpc_client:close(Clnt).

test_set_auth_sys({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    ?assertEqual(ok, nfs_rpc_client:set_auth(Clnt, {auth_sys, 0, <<"localhost">>, 0, 0, []})),
    nfs_rpc_client:close(Clnt).

test_get_stats({Port, _, _}) ->
    {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM, ?TEST_VERSION, tcp, Port),
    {ok, Stats} = nfs_rpc_client:get_stats(Clnt),
    ?assert(is_list(Stats)),
    ?assertEqual(?TEST_PROGRAM, proplists:get_value(rpc_program, Stats)),
    ?assertEqual(?TEST_VERSION, proplists:get_value(rpc_version, Stats)),
    ?assertEqual(tcp, proplists:get_value(proto, Stats)),
    nfs_rpc_client:close(Clnt).

%%======================================================================
%% Retry timeout tests
%%======================================================================
retry_timeout_test_() ->
    {setup,
     fun setup_tcp_server/0,
     fun cleanup_tcp_server/1,
     fun({Port, _, _}) ->
             [
              {"Get/Set retry timeout",
               fun() ->
                       {ok, Clnt} = nfs_rpc_client:open(?TEST_HOST, ?TEST_PROGRAM,
                                                        ?TEST_VERSION, tcp, Port),
                       InitialRetry = nfs_rpc_client:get_retry_timeout(Clnt),
                       ?assertEqual(2, InitialRetry),  %% Default is 2 seconds
                       ?assertEqual(ok, nfs_rpc_client:set_retry_timeout(Clnt, 5)),
                       ?assertEqual(5, nfs_rpc_client:get_retry_timeout(Clnt)),
                       nfs_rpc_client:close(Clnt)
               end}
             ]
     end}.
