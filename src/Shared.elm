module Shared exposing
    ( Flags, decoder
    , Model, Msg
    , init, update, subscriptions
    )

{-|

@docs Flags, decoder
@docs Model, Msg
@docs init, update, subscriptions

-}

import Effect exposing (Effect)
import Http
import Json.Decode
import Json.Encode as Encode
import Route exposing (Route)
import Shared.Broadcast as Broadcast
import Shared.Model
import Shared.Msg



-- FLAGS


type alias Flags =
    {}


decoder : Json.Decode.Decoder Flags
decoder =
    Json.Decode.succeed {}



-- INIT


type alias Model =
    Shared.Model.Model


init : Result Json.Decode.Error Flags -> Route () -> ( Model, Effect Msg )
init _ _ =
    ( Shared.Model.init
    , Effect.none
    )



-- UPDATE


type alias Msg =
    Shared.Msg.Msg


update : Route () -> Msg -> Model -> ( Model, Effect Msg )
update _ msg model =
    case msg of
        Shared.Msg.NoOp ->
            ( model
            , Effect.none
            )

        Shared.Msg.FireTheMissiles target ->
            ( model
            , Effect.sendCmd <|
                Http.post
                    { url = "https://httpbin.org/post"
                    , body =
                        Http.jsonBody <|
                            Encode.object
                                [ ( "x", Encode.int target.x )
                                , ( "y", Encode.int target.y )
                                ]
                    , expect = Http.expectWhatever (Shared.Msg.MissilesFired target)
                    }
            )

        Shared.Msg.MissilesFired target result ->
            case result of
                Ok _ ->
                    ( { model | destroyedTargets = target :: model.destroyedTargets }
                    , Effect.broadcast (Broadcast.MissilesFired result)
                    )

                Err _ ->
                    ( model
                    , Effect.broadcast (Broadcast.MissilesFired result)
                    )



-- SUBSCRIPTIONS


subscriptions : Route () -> Model -> Sub Msg
subscriptions _ _ =
    Sub.none
