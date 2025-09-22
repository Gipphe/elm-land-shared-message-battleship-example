module Shared.Model exposing (Model, init)

{-| -}

import Target exposing (Target)


{-| Normally, this value would live in "Shared.elm"
but that would lead to a circular dependency import cycle.

For that reason, both `Shared.Model` and `Shared.Msg` are in their
own file, so they can be imported by `Effect.elm`

-}
type alias Model =
    { destroyedTargets : List Target
    , allTargets : List Target
    }


init : Model
init =
    { destroyedTargets = []
    , allTargets =
        [ Target 0 1
        , Target 1 2
        , Target 10 0
        ]
    }
