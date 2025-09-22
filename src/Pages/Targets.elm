module Pages.Targets exposing (Model, Msg, page)

import Effect exposing (Effect)
import Html exposing (Html)
import Html.Attributes
import Html.Events as Events
import Json.Decode as Decode
import Page exposing (Page)
import Route exposing (Route)
import Shared
import Shared.Broadcast exposing (Broadcast(..))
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
    { inFlight : List Target
    }


init : () -> ( Model, Effect Msg )
init () =
    ( { inFlight = []
      }
    , Effect.none
    )



-- UPDATE


type Msg
    = NoOp
    | Broadcast (Result Decode.Error Broadcast)
    | Fire Target


update : Msg -> Model -> ( Model, Effect Msg )
update msg model =
    case msg of
        NoOp ->
            ( model
            , Effect.none
            )

        Fire target ->
            ( { model | inFlight = target :: model.inFlight }
            , Effect.fireTheMissiles target
            )

        Broadcast (Ok (MissilesFired _)) ->
            ( { model | inFlight = [] }
            , Effect.none
            )

        Broadcast err ->
            Debug.log ("Err: " ++ Debug.toString err) ( model, Effect.none )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Effect.onBroadcast Broadcast



-- VIEW


view : Shared.Model -> Model -> View Msg
view shared model =
    { title = "Pages.Targets"
    , body =
        [ Html.text "/targets"
        , Html.ul [] <| List.map viewTarget shared.allTargets
        , Html.text "in flight"
        , Html.ul [] <| List.map viewTarget model.inFlight
        , Html.text "destroyed"
        , Html.ul [] <| List.map viewDestroyed shared.destroyedTargets
        ]
    }


viewDestroyed : Target -> Html msg
viewDestroyed target =
    Html.li [ Html.Attributes.style "color" "red" ]
        [ Html.text <| String.fromInt target.x ++ ", " ++ String.fromInt target.y
        ]


viewTarget : Target -> Html Msg
viewTarget target =
    Html.li []
        [ Html.text <| String.fromInt target.x ++ ", " ++ String.fromInt target.y
        , Html.button [ Events.onClick (Fire target) ] [ Html.text "Fire" ]
        ]
