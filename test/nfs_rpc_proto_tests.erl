%%======================================================================
%%
%% NFS RPC Server - Protocol Handler Tests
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
-module(nfs_rpc_proto_tests).

-include_lib("eunit/include/eunit.hrl").

%%======================================================================
%% client_ip tests
%%======================================================================
client_ip_sock_test() ->
    %% Create a mock client record with addr = sock
    %% Note: We can't fully test this without a real socket,
    %% but we can test the function exists and handles the record
    Clnt = {client, undefined, sock, 0, undefined},
    %% This should return an error since socket is undefined
    Result = (catch nfs_rpc_proto:client_ip(Clnt)),
    %% We expect an error because socket is undefined
    ?assertMatch({'EXIT', _}, Result).

client_ip_addr_test() ->
    %% Create a mock client record with explicit address
    Clnt = {client, undefined, {{127, 0, 0, 1}, 12345}, 0, undefined},
    Result = nfs_rpc_proto:client_ip(Clnt),
    ?assertEqual({ok, {{127, 0, 0, 1}, 12345}}, Result).

%%======================================================================
%% client_socket tests
%%======================================================================
client_socket_test() ->
    MockSocket = make_ref(),
    Clnt = {client, MockSocket, sock, 0, undefined},
    Result = nfs_rpc_proto:client_socket(Clnt),
    ?assertEqual(MockSocket, Result).
