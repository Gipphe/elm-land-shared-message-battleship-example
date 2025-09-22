module Shared.Broadcast exposing
    ( Broadcast(..)
    , decoder
    , encode
    )

import Http
import Json.Decode as Decode exposing (Decoder)
import Json.Encode as Encode


type Broadcast
    = MissilesFired (Result Http.Error ())


decoder : Decoder Broadcast
decoder =
    Decode.field "kind" Decode.string
        |> Decode.andThen
            (\s ->
                case s of
                    "MissilesFired" ->
                        Decode.map
                            MissilesFired
                            (Decode.field "result" (resultDecoder errorDecoder (Decode.succeed ())))

                    _ ->
                        Decode.fail <| "Invalid Broadcast kind: " ++ s
            )


resultDecoder :
    Decoder err
    -> Decoder a
    -> Decoder (Result err a)
resultDecoder errDecoder valDecoder =
    Decode.field "kind" Decode.string
        |> Decode.andThen
            (\s ->
                case s of
                    "Ok" ->
                        Decode.map Ok (Decode.field "value" valDecoder)

                    "Err" ->
                        Decode.map Err (Decode.field "error" errDecoder)

                    _ ->
                        Decode.fail <| "Invalid result kind: " ++ s
            )


encode : Broadcast -> Encode.Value
encode b =
    case b of
        MissilesFired res ->
            Encode.object
                [ ( "kind", Encode.string "MissilesFired" )
                , ( "result"
                  , encodeResult encodeError (\_ -> Encode.null) res
                  )
                ]


encodeResult :
    (err -> Encode.Value)
    -> (a -> Encode.Value)
    -> Result err a
    -> Encode.Value
encodeResult encodeErr encodeVal res =
    case res of
        Ok val ->
            Encode.object
                [ ( "kind", Encode.string "Ok" )
                , ( "value", encodeVal val )
                ]

        Err err ->
            Encode.object
                [ ( "kind", Encode.string "Err" )
                , ( "error", encodeErr err )
                ]


errorDecoder : Decoder Http.Error
errorDecoder =
    Decode.field "kind" Decode.string
        |> Decode.andThen
            (\kind ->
                case kind of
                    "BadUrl" ->
                        Decode.map Http.BadUrl
                            (Decode.field "url" Decode.string)

                    "Timeout" ->
                        Decode.succeed Http.Timeout

                    "NetworkError" ->
                        Decode.succeed Http.NetworkError

                    "BadStatus" ->
                        Decode.map Http.BadStatus (Decode.field "code" Decode.int)

                    "BadBody" ->
                        Decode.map Http.BadBody (Decode.field "reason" Decode.string)

                    _ ->
                        Decode.fail <| "Invalid kind for Http.Detailed.Error: '" ++ kind ++ "'"
            )


encodeError : Http.Error -> Encode.Value
encodeError e =
    case e of
        Http.BadUrl url ->
            Encode.object
                [ ( "kind", Encode.string "BadUrl" )
                , ( "url", Encode.string url )
                ]

        Http.Timeout ->
            Encode.object
                [ ( "kind", Encode.string "Timeout" )
                ]

        Http.NetworkError ->
            Encode.object
                [ ( "kind", Encode.string "NetworkError" )
                ]

        Http.BadStatus code ->
            Encode.object
                [ ( "kind", Encode.string "BadStatus" )
                , ( "code", Encode.int code )
                ]

        Http.BadBody reason ->
            Encode.object
                [ ( "kind", Encode.string "BadBody" )
                , ( "reason", Encode.string reason )
                ]
