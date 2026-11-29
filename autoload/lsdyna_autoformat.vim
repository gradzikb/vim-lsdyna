"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  10.08.2022
"
"-------------------------------------------------------------------------------

function! lsdyna_autoformat#Autoformat() range

  let kw = lsdyna_parser#Keyword({})
  call kw._Autodetect()
  call kw.Layout(kw)

  " PARAMETER_EXPRESSION -------------------------------------------------------
  if kw.name =~? 'PARAMETER_EXPRESSION'

    for l in range(a:firstline, a:lastline)
      let line = getline(l)
      if line[0] =~? '[*$]'
        continue
      endif

      let layout = kw.layout[l-kw.FIRST]
      " continue line is format differently than 1st expresion line
      if layout[0].header == 'empty'
        let line = [repeat(' ', layout[0].len), trim(line)] 
      else
        let line = line->split('\s\+')
        let line = [line[0], line[1], line[2:]->join()]
      endif

      for c in range(line->len())
        if layout[c].header == 'expr'
          let line[c] = (' '..line[c])->printf('%-'..(layout[c].len-1)..'s')
        else
          let line[c] = line[c]->printf('%'..layout[c].len..'s')
        endif
      endfor
      call setline(l, line->join('')->trim(' ',2))
    endfor

  else

    " DEFAULT ------------------------------------------------------------------
    for l in range(a:firstline, a:lastline)

      let line = getline(l)

      if line[0] =~? '[*$]'
        continue
      endif

      let layout = kw.layout[l-kw.FIRST]
      let line = line->split('\s*,\s*\|\s\+')

      " loop over columns in line
      for c in range(line->len())
        " character fields left adjusted, otherwise right adjusted
        " exception is for paramter name
        "if layout[c].type ==? 'C'
        if layout[c].type ==? 'C' && layout[c].header !~? 'prmr\d'
          let line[c] = line[c]->printf('%-'..layout[c].len..'s')
        else
          let line[c] = line[c]->printf('%'..layout[c].len..'s')
        endif
      endfor

      call setline(l, line->join('')->trim(' ',2))

    endfor

  endif

endfunction

"-------------------------------------EOF---------------------------------------
