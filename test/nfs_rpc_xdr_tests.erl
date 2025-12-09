%%======================================================================
%%
%% NFS RPC Server - XDR Encoding/Decoding Tests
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
-module(nfs_rpc_xdr_tests).

-include_lib("eunit/include/eunit.hrl").

%%======================================================================
%% msg_type encoding/decoding tests
%%======================================================================
msg_type_encode_test_() ->
    [
     ?_assertEqual(<<0:32>>, nfs_rpc_xdr:enc_msg_type('CALL')),
     ?_assertEqual(<<1:32>>, nfs_rpc_xdr:enc_msg_type('REPLY'))
    ].

msg_type_decode_test_() ->
    [
     ?_assertEqual({'CALL', 4}, nfs_rpc_xdr:dec_msg_type(<<0:32>>, 0)),
     ?_assertEqual({'REPLY', 4}, nfs_rpc_xdr:dec_msg_type(<<1:32>>, 0))
    ].

msg_type_i2a_test_() ->
    [
     ?_assertEqual('CALL', nfs_rpc_xdr:dec_msg_type_i2a(0)),
     ?_assertEqual('REPLY', nfs_rpc_xdr:dec_msg_type_i2a(1))
    ].

%%======================================================================
%% reply_stat encoding/decoding tests
%%======================================================================
reply_stat_encode_test_() ->
    [
     ?_assertEqual(<<0:32>>, nfs_rpc_xdr:enc_reply_stat('MSG_ACCEPTED')),
     ?_assertEqual(<<1:32>>, nfs_rpc_xdr:enc_reply_stat('MSG_DENIED'))
    ].

reply_stat_decode_test_() ->
    [
     ?_assertEqual({'MSG_ACCEPTED', 4}, nfs_rpc_xdr:dec_reply_stat(<<0:32>>, 0)),
     ?_assertEqual({'MSG_DENIED', 4}, nfs_rpc_xdr:dec_reply_stat(<<1:32>>, 0))
    ].

%%======================================================================
%% accept_stat encoding/decoding tests
%%======================================================================
accept_stat_encode_test_() ->
    [
     ?_assertEqual(<<0:32>>, nfs_rpc_xdr:enc_accept_stat('SUCCESS')),
     ?_assertEqual(<<1:32>>, nfs_rpc_xdr:enc_accept_stat('PROG_UNAVAIL')),
     ?_assertEqual(<<2:32>>, nfs_rpc_xdr:enc_accept_stat('PROG_MISMATCH')),
     ?_assertEqual(<<3:32>>, nfs_rpc_xdr:enc_accept_stat('PROC_UNAVAIL')),
     ?_assertEqual(<<4:32>>, nfs_rpc_xdr:enc_accept_stat('GARBAGE_ARGS')),
     ?_assertEqual(<<5:32>>, nfs_rpc_xdr:enc_accept_stat('SYSTEM_ERR'))
    ].

accept_stat_decode_test_() ->
    [
     ?_assertEqual({'SUCCESS', 4}, nfs_rpc_xdr:dec_accept_stat(<<0:32>>, 0)),
     ?_assertEqual({'PROG_UNAVAIL', 4}, nfs_rpc_xdr:dec_accept_stat(<<1:32>>, 0)),
     ?_assertEqual({'PROG_MISMATCH', 4}, nfs_rpc_xdr:dec_accept_stat(<<2:32>>, 0)),
     ?_assertEqual({'PROC_UNAVAIL', 4}, nfs_rpc_xdr:dec_accept_stat(<<3:32>>, 0)),
     ?_assertEqual({'GARBAGE_ARGS', 4}, nfs_rpc_xdr:dec_accept_stat(<<4:32>>, 0)),
     ?_assertEqual({'SYSTEM_ERR', 4}, nfs_rpc_xdr:dec_accept_stat(<<5:32>>, 0))
    ].

%%======================================================================
%% reject_stat encoding/decoding tests
%%======================================================================
reject_stat_encode_test_() ->
    [
     ?_assertEqual(<<0:32>>, nfs_rpc_xdr:enc_reject_stat('RPC_MISMATCH')),
     ?_assertEqual(<<1:32>>, nfs_rpc_xdr:enc_reject_stat('AUTH_ERROR'))
    ].

reject_stat_decode_test_() ->
    [
     ?_assertEqual({'RPC_MISMATCH', 4}, nfs_rpc_xdr:dec_reject_stat(<<0:32>>, 0)),
     ?_assertEqual({'AUTH_ERROR', 4}, nfs_rpc_xdr:dec_reject_stat(<<1:32>>, 0))
    ].

%%======================================================================
%% auth_stat encoding/decoding tests
%%======================================================================
auth_stat_encode_test_() ->
    [
     ?_assertEqual(<<0:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_OK')),
     ?_assertEqual(<<1:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_BADCRED')),
     ?_assertEqual(<<2:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_REJECTEDCRED')),
     ?_assertEqual(<<3:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_BADVERF')),
     ?_assertEqual(<<4:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_REJECTEDVERF')),
     ?_assertEqual(<<5:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_TOOWEAK')),
     ?_assertEqual(<<6:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_INVALIDRESP')),
     ?_assertEqual(<<7:32>>, nfs_rpc_xdr:enc_auth_stat('AUTH_FAILED'))
    ].

auth_stat_decode_test_() ->
    [
     ?_assertEqual({'AUTH_OK', 4}, nfs_rpc_xdr:dec_auth_stat(<<0:32>>, 0)),
     ?_assertEqual({'AUTH_BADCRED', 4}, nfs_rpc_xdr:dec_auth_stat(<<1:32>>, 0)),
     ?_assertEqual({'AUTH_REJECTEDCRED', 4}, nfs_rpc_xdr:dec_auth_stat(<<2:32>>, 0)),
     ?_assertEqual({'AUTH_BADVERF', 4}, nfs_rpc_xdr:dec_auth_stat(<<3:32>>, 0)),
     ?_assertEqual({'AUTH_REJECTEDVERF', 4}, nfs_rpc_xdr:dec_auth_stat(<<4:32>>, 0)),
     ?_assertEqual({'AUTH_TOOWEAK', 4}, nfs_rpc_xdr:dec_auth_stat(<<5:32>>, 0)),
     ?_assertEqual({'AUTH_INVALIDRESP', 4}, nfs_rpc_xdr:dec_auth_stat(<<6:32>>, 0)),
     ?_assertEqual({'AUTH_FAILED', 4}, nfs_rpc_xdr:dec_auth_stat(<<7:32>>, 0))
    ].

%%======================================================================
%% auth_flavor encoding/decoding tests
%%======================================================================
auth_flavor_encode_test_() ->
    [
     ?_assertEqual(<<0:32>>, nfs_rpc_xdr:enc_auth_flavor('AUTH_NONE')),
     ?_assertEqual(<<1:32>>, nfs_rpc_xdr:enc_auth_flavor('AUTH_SYS')),
     ?_assertEqual(<<2:32>>, nfs_rpc_xdr:enc_auth_flavor('AUTH_SHORT'))
    ].

auth_flavor_decode_test_() ->
    [
     ?_assertEqual({'AUTH_NONE', 4}, nfs_rpc_xdr:dec_auth_flavor(<<0:32>>, 0)),
     ?_assertEqual({'AUTH_SYS', 4}, nfs_rpc_xdr:dec_auth_flavor(<<1:32>>, 0)),
     ?_assertEqual({'AUTH_SHORT', 4}, nfs_rpc_xdr:dec_auth_flavor(<<2:32>>, 0))
    ].

%%======================================================================
%% opaque_auth encoding/decoding tests
%%======================================================================
opaque_auth_roundtrip_test_() ->
    AuthNone = {'AUTH_NONE', <<>>},
    AuthData = {'AUTH_SYS', <<"test">>},
    [
     ?_test(begin
                Encoded = iolist_to_binary(nfs_rpc_xdr:enc_opaque_auth(AuthNone)),
                {Decoded, _Off} = nfs_rpc_xdr:dec_opaque_auth(Encoded, 0),
                ?assertEqual(AuthNone, Decoded)
            end),
     ?_test(begin
                Encoded = iolist_to_binary(nfs_rpc_xdr:enc_opaque_auth(AuthData)),
                {Decoded, _Off} = nfs_rpc_xdr:dec_opaque_auth(Encoded, 0),
                ?assertEqual(AuthData, Decoded)
            end)
    ].

%%======================================================================
%% call_body encoding/decoding tests
%%======================================================================
call_body_roundtrip_test() ->
    CallBody = {2, 100000, 2, 0, {'AUTH_NONE', <<>>}, {'AUTH_NONE', <<>>}},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_call_body(CallBody)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_call_body(Encoded, 0),
    ?assertEqual(CallBody, Decoded).

%%======================================================================
%% rpc_msg roundtrip tests (CALL)
%%======================================================================
rpc_msg_call_roundtrip_test() ->
    Xid = 12345,
    CallBody = {2, 100000, 2, 0, {'AUTH_NONE', <<>>}, {'AUTH_NONE', <<>>}},
    RpcMsg = {Xid, {'CALL', CallBody}},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_rpc_msg(RpcMsg)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_rpc_msg(Encoded, 0),
    ?assertEqual(RpcMsg, Decoded).

%%======================================================================
%% rpc_msg roundtrip tests (REPLY - MSG_ACCEPTED SUCCESS)
%%======================================================================
rpc_msg_reply_accepted_success_roundtrip_test() ->
    Xid = 12345,
    AcceptedReply = {{'AUTH_NONE', <<>>}, {'SUCCESS', <<>>}},
    ReplyBody = {'MSG_ACCEPTED', AcceptedReply},
    RpcMsg = {Xid, {'REPLY', ReplyBody}},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_rpc_msg(RpcMsg)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_rpc_msg(Encoded, 0),
    ?assertEqual(RpcMsg, Decoded).

%%======================================================================
%% rpc_msg roundtrip tests (REPLY - MSG_ACCEPTED PROG_MISMATCH)
%%======================================================================
rpc_msg_reply_prog_mismatch_roundtrip_test() ->
    Xid = 12345,
    AcceptedReply = {{'AUTH_NONE', <<>>}, {'PROG_MISMATCH', {1, 3}}},
    ReplyBody = {'MSG_ACCEPTED', AcceptedReply},
    RpcMsg = {Xid, {'REPLY', ReplyBody}},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_rpc_msg(RpcMsg)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_rpc_msg(Encoded, 0),
    ?assertEqual(RpcMsg, Decoded).

%%======================================================================
%% rpc_msg roundtrip tests (REPLY - MSG_DENIED RPC_MISMATCH)
%%======================================================================
rpc_msg_reply_rpc_mismatch_roundtrip_test() ->
    Xid = 12345,
    RejectedReply = {'RPC_MISMATCH', {2, 2}},
    ReplyBody = {'MSG_DENIED', RejectedReply},
    RpcMsg = {Xid, {'REPLY', ReplyBody}},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_rpc_msg(RpcMsg)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_rpc_msg(Encoded, 0),
    ?assertEqual(RpcMsg, Decoded).

%%======================================================================
%% rpc_msg roundtrip tests (REPLY - MSG_DENIED AUTH_ERROR)
%%======================================================================
rpc_msg_reply_auth_error_roundtrip_test() ->
    Xid = 12345,
    RejectedReply = {'AUTH_ERROR', 'AUTH_TOOWEAK'},
    ReplyBody = {'MSG_DENIED', RejectedReply},
    RpcMsg = {Xid, {'REPLY', ReplyBody}},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_rpc_msg(RpcMsg)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_rpc_msg(Encoded, 0),
    ?assertEqual(RpcMsg, Decoded).

%%======================================================================
%% authsys_parms encoding/decoding tests
%%======================================================================
authsys_parms_roundtrip_test() ->
    AuthSys = {1234567890, <<"hostname">>, 1000, 1000, [100, 200, 300]},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_authsys_parms(AuthSys)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_authsys_parms(Encoded, 0),
    ?assertEqual(AuthSys, Decoded).

authsys_parms_empty_gids_test() ->
    AuthSys = {0, <<"test">>, 0, 0, []},
    Encoded = iolist_to_binary(nfs_rpc_xdr:enc_authsys_parms(AuthSys)),
    {Decoded, _Off} = nfs_rpc_xdr:dec_authsys_parms(Encoded, 0),
    ?assertEqual(AuthSys, Decoded).
