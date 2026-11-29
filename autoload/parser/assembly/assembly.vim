"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  23.10 2019
"
" History of change:
"
" v1.0.0
"   - initial version
"
"-------------------------------------------------------------------------------

"-------------------------------------------------------------------------------
"    CLASS
"-------------------------------------------------------------------------------

function! parser#assembly#assembly#Assembly() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   Represent *ASSEMBLY object.
  "-----------------------------------------------------------------------------

  let datalines  = self.Datalines()

  "-----------------------------------------------------------------------------
  " members
  let self.id    = str2nr(datalines[1][:9])
  let self.title = trim(datalines[1][10:])

  "-----------------------------------------------------------------------------
  " methods
  let self.Layout  = function('s:Layout')

  "-----------------------------------------------------------------------------
  " get rid of members/methods you do not want to inherit
  call filter(self, 'v:key[0] != "_"')

  return [self]

endfunction

"-------------------------------------------------------------------------------
"    METHODS
"-------------------------------------------------------------------------------

def s:Layout(kw: dict<any>)

  s:layout = [[
      {header: 'kwname', len: 80, type: 'C'}
      ]]
  #-----------------------------------------------------------------------------
  # set cards list
  s:cards = []
  #s:cards += [function('s:Card1')]
  #-----------------------------------------------------------------------------
  # main loop over datalines
  var dlnr = 0
  for i in range(1, kw.lines->len() - 1)
    if kw.lines[i][0] == '$'
      s:CardComment()
    else
      call(s:cards->get(dlnr, function('s:Card1')), [])
      dlnr += 1
    endif
  endfor
  kw.layout = s:layout

enddef

"-------------------------------------------------------------------------------
"    CARDS
"-------------------------------------------------------------------------------

function s:CardComment()
  let s:layout += [[
    \ #{header:'comment', len:80, type:'C'},
    \ ]]
endfunction

function s:Card1()
  let s:layout += [[
    \ #{header: 'col1', len:10, type:'I'},
    \ #{header: 'col2', len:10, type:'I'},
    \ #{header: 'col3', len:10, type:'I'},
    \ #{header: 'col4', len:10, type:'I'},
    \ #{header: 'col5', len:10, type:'I'},
    \ #{header: 'col6', len:10, type:'I'},
    \ #{header: 'col7', len:10, type:'I'},
    \ #{header: 'col8', len:10, type:'I'},
    \ ]]
endfunction

"-------------------------------------EOF---------------------------------------
