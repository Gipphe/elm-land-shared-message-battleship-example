module Pages.Home_ exposing (page)

import Html
import Route.Path
import View exposing (View)


page : View msg
page =
    { title = "Homepage"
    , body =
        [ Html.text "Hello, world!"
        , Html.ul [] <|
            List.map
                (\r ->
                    Html.li []
                        [ Html.a
                            [ Route.Path.href r ]
                            [ Html.text <| Route.Path.toString r ]
                        ]
                )
                [ Route.Path.Map, Route.Path.Targets ]
        ]
    }
