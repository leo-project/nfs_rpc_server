%%======================================================================
%%
%% NFS RPC Server - Portmap XDR Encoding/Decoding Tests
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
-module(pmap_xdr_tests).

-include_lib("eunit/include/eunit.hrl").

%%======================================================================
%% mapping encoding/decoding tests
%%======================================================================
mapping_roundtrip_test() ->
    %% {prog, vers, prot, port}
    Mapping = {100000, 2, 6, 111},
    Encoded = iolist_to_binary(pmap_xdr:enc_mapping(Mapping)),
    {Decoded, _Off} = pmap_xdr:dec_mapping(Encoded, 0),
    ?assertEqual(Mapping, Decoded).

mapping_encode_test() ->
    Mapping = {100003, 3, 6, 2049},
    Expected = <<100003:32, 3:32, 6:32, 2049:32>>,
    Encoded = iolist_to_binary(pmap_xdr:enc_mapping(Mapping)),
    ?assertEqual(Expected, Encoded).

mapping_decode_test() ->
    Binary = <<100003:32, 3:32, 6:32, 2049:32>>,
    Expected = {100003, 3, 6, 2049},
    {Decoded, Off} = pmap_xdr:dec_mapping(Binary, 0),
    ?assertEqual(Expected, Decoded),
    ?assertEqual(16, Off).

%%======================================================================
%% pmaplist encoding/decoding tests
%%======================================================================
pmaplist_void_roundtrip_test() ->
    Encoded = iolist_to_binary(pmap_xdr:enc_pmaplist(void)),
    {Decoded, _Off} = pmap_xdr:dec_pmaplist(Encoded, 0),
    ?assertEqual(void, Decoded).

pmaplist_single_roundtrip_test() ->
    Mapping = {100000, 2, 6, 111},
    PmapList = {Mapping, void},
    Encoded = iolist_to_binary(pmap_xdr:enc_pmaplist(PmapList)),
    {Decoded, _Off} = pmap_xdr:dec_pmaplist(Encoded, 0),
    ?assertEqual(PmapList, Decoded).

pmaplist_multiple_roundtrip_test() ->
    Mapping1 = {100000, 2, 6, 111},
    Mapping2 = {100003, 3, 6, 2049},
    Mapping3 = {100005, 1, 17, 635},
    PmapList = {Mapping1, {Mapping2, {Mapping3, void}}},
    Encoded = iolist_to_binary(pmap_xdr:enc_pmaplist(PmapList)),
    {Decoded, _Off} = pmap_xdr:dec_pmaplist(Encoded, 0),
    ?assertEqual(PmapList, Decoded).

%%======================================================================
%% call_args encoding/decoding tests
%%======================================================================
call_args_roundtrip_test() ->
    %% {prog, vers, proc, args}
    CallArgs = {100000, 2, 3, <<"test args">>},
    Encoded = iolist_to_binary(pmap_xdr:enc_call_args(CallArgs)),
    {Decoded, _Off} = pmap_xdr:dec_call_args(Encoded, 0),
    ?assertEqual(CallArgs, Decoded).

call_args_empty_data_test() ->
    CallArgs = {100003, 3, 0, <<>>},
    Encoded = iolist_to_binary(pmap_xdr:enc_call_args(CallArgs)),
    {Decoded, _Off} = pmap_xdr:dec_call_args(Encoded, 0),
    ?assertEqual(CallArgs, Decoded).

%%======================================================================
%% call_result encoding/decoding tests
%%======================================================================
call_result_roundtrip_test() ->
    %% {port, res}
    CallResult = {2049, <<"result data">>},
    Encoded = iolist_to_binary(pmap_xdr:enc_call_result(CallResult)),
    {Decoded, _Off} = pmap_xdr:dec_call_result(Encoded, 0),
    ?assertEqual(CallResult, Decoded).

call_result_empty_data_test() ->
    CallResult = {111, <<>>},
    Encoded = iolist_to_binary(pmap_xdr:enc_call_result(CallResult)),
    {Decoded, _Off} = pmap_xdr:dec_call_result(Encoded, 0),
    ?assertEqual(CallResult, Decoded).

%%======================================================================
%% XDR alignment tests
%%======================================================================
call_args_alignment_test_() ->
    %% Test various data sizes to verify proper XDR alignment
    [
     ?_test(begin
                CallArgs = {100000, 2, 0, <<"a">>},  %% 1 byte -> needs 3 bytes padding
                Encoded = iolist_to_binary(pmap_xdr:enc_call_args(CallArgs)),
                {Decoded, _Off} = pmap_xdr:dec_call_args(Encoded, 0),
                ?assertEqual(CallArgs, Decoded)
            end),
     ?_test(begin
                CallArgs = {100000, 2, 0, <<"ab">>},  %% 2 bytes -> needs 2 bytes padding
                Encoded = iolist_to_binary(pmap_xdr:enc_call_args(CallArgs)),
                {Decoded, _Off} = pmap_xdr:dec_call_args(Encoded, 0),
                ?assertEqual(CallArgs, Decoded)
            end),
     ?_test(begin
                CallArgs = {100000, 2, 0, <<"abc">>},  %% 3 bytes -> needs 1 byte padding
                Encoded = iolist_to_binary(pmap_xdr:enc_call_args(CallArgs)),
                {Decoded, _Off} = pmap_xdr:dec_call_args(Encoded, 0),
                ?assertEqual(CallArgs, Decoded)
            end),
     ?_test(begin
                CallArgs = {100000, 2, 0, <<"abcd">>},  %% 4 bytes -> no padding needed
                Encoded = iolist_to_binary(pmap_xdr:enc_call_args(CallArgs)),
                {Decoded, _Off} = pmap_xdr:dec_call_args(Encoded, 0),
                ?assertEqual(CallArgs, Decoded)
            end)
    ].
