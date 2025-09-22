module Pages.Map exposing (Model, Msg, page)

import Effect exposing (Effect)
import Html exposing (Html)
import Json.Decode as Decode
import Page exposing (Page)
import Route exposing (Route)
import Shared
import Shared.Broadcast exposing (Broadcast)
import Target exposing (Target)
import View exposing (View)


page : Shared.Model -> Route () -> Page Model Msg
page shared _ =
    Page.new
        { init = init
        , update = update
        , subscriptions = subscriptions
        , view = view shared
        }



-- INIT


type alias Model =
    {}


init : () -> ( Model, Effect Msg )
init () =
    ( {}
    , Effect.none
    )



-- UPDATE


type Msg
    = NoOp
    | Broadcast (Result Decode.Error Broadcast)


update : Msg -> Model -> ( Model, Effect Msg )
update msg model =
    case msg of
        NoOp ->
            ( model
            , Effect.none
            )

        Broadcast _ ->
            -- Do fancy stuff here
            ( model, Effect.none )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Effect.onBroadcast Broadcast



-- VIEW


view : Shared.Model -> Model -> View Msg
view shared _ =
    { title = "Pages.Map"
    , body =
        [ Html.text "/map"
        , Html.ul [] <| List.map viewDestroyed shared.destroyedTargets
        ]
    }


viewDestroyed : Target -> Html msg
viewDestroyed target =
    Html.li []
        [ Html.text <| String.fromInt target.x ++ ", " ++ String.fromInt target.y
        ]
