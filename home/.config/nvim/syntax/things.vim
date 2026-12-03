if exists("b:current_syntax")
  finish
endif

syn match thingsBullet "^\s*-\s"
syn match thingsStar "^\s*★.*" contains=thingsStarMark,thingsBold
syn match thingsStarMark "★" contained
syn match thingsBold "\*\*[^*]\+\*\*"

hi def link thingsBullet Comment
hi def link thingsStarMark Special
hi def thingsStar gui=bold cterm=bold
hi def thingsBold gui=bold cterm=bold

let b:current_syntax = "things"
