"-------------------------------------BOF---------------------------------------
"
" Vim filetype plugin file
"
" Language:     VIM Script
" Filetype:     LS-Dyna FE solver input file
" Maintainer:   Bartosz Gradzik <bartosz.gradzik@hotmail.com>
" Last Change:  13.10.2019
"
" History of change:
"
" v1.0.0
"   - initial version
"
"-------------------------------------------------------------------------------

function! lsdyna_manager#Manager(bang, kword) abort

  "-----------------------------------------------------------------------------
  " Main function trigger for 'LsManager' command. It serach all a:kword in
  " inputdeck and build qf list.
  " Arguments:
  " - bang : false - search in current file only
  "        :  true - search in all *INCLUDE files
  " - kword : keyword(s) to search
  " Return:
  " - None
  "-----------------------------------------------------------------------------

  " global list to store all parameters {pname:peval}
  " I need this list for evaluation of all parameters
  let g:lsdyna_manager_parameters = {}

  " w/o  bang --> search keyword in current buffer only
  " with bang --> search keyword in all *INCLUDE files
  if a:bang
    let qfid = lsdyna_vimgrep#Vimgrep(a:kword, #{includes:1})
    let command = 'LsKwordManager! ' .. a:kword
  else
    let qfid = lsdyna_vimgrep#Vimgrep(a:kword, #{includes:0})
    let command = 'LsKwordManager ' .. a:kword
  endif

  " list of items found by vimgrep
  let vimgrepQfList = getqflist({'id':qfid, 'items':0}).items 

  " oops ... I found nothing ... goodbye
  if len(vimgrepQfList) == 0
    echo 'No '..a:kword..' found.'
    return
  endif

  " mark 'X' is used with <ESC> mapping, with <ESC> I want to go back to
  " orginal position, or I will be set in qf item position
  normal! mX

  " parse each entry from vimgrep into keyword type
  let qflist = []
  for item in vimgrepQfList
    let kwords = lsdyna_parser#Keyword(item.lnum, item.bufnr, '')
    " if I make list of all keywords (:LsManager '*') parse all items as 'kword'
    " in other case try to autodetec keywords
    let kwords_obj = call(kwords[a:kword=='*'?'_Kword':'_Autodetect'], [], kwords)
    call extend(qflist, map(kwords_obj, 'v:val.Qf()'))
  endfor

  "-----------------------------------------------------------------------------
  " define functions used to set quickfix window style depend on content

  " set qf window format
  let kword_len = a:kword->split()->len()
  if a:kword ==? '*' || qflist[0].type ==? 'U'
  " not parsed keywword qf window style
    let quickfixtype = 'keyword_no_parse'
    let quickfixtextfunc = 'lsdyna_quickfix#KeywordNoParse_textfunc'
    let quickfixbufferfunc = 'lsdyna_quickfix#KeywordNoParse_bufferfunc'
  " includes qf window style
  elseif kword_len == 1 && a:kword =~? '^*\?INC'
    let quickfixtype = 'include'
    let quickfixtextfunc = 'lsdyna_quickfix#Include_textfunc'
    let quickfixbufferfunc = 'lsdyna_quickfix#Include_bufferfunc'
  " parameters qf window style
  elseif kword_len == 1 && a:kword =~? '^*\?PARA'
    let quickfixtype = 'parameter'
    let quickfixtextfunc = 'lsdyna_quickfix#Parameter_textfunc'
    let quickfixbufferfunc = 'lsdyna_quickfix#Parameter_bufferfunc'
  " parsed keyword qf window style
  else
    let quickfixtype = 'keyword'
    let quickfixtextfunc = 'lsdyna_quickfix#Keyword_textfunc'
    let quickfixbufferfunc = 'lsdyna_quickfix#Keyword_bufferfunc'
  endif

  "-----------------------------------------------------------------------------
  " set new qf list with new items
  call setqflist([], ' ', #{title            : 'LsKwordManager '..a:kword,
  \                         items            : qflist,
  \                         quickfixtextfunc : quickfixtextfunc,
  \                         context          : {'type'              :quickfixtype,
  \                                             'quickfixbufferfunc':quickfixbufferfunc,
  \                                             'quickfixtextfunc'  :quickfixtextfunc,
  \                                             'command'           :command},
  \                       })

  " save qf list id so I can used it from history
  " history for includes is kept separately
  let qfid = getqflist({'id':0}).id 
  let g:lsdyna_qfid_last = qfid
  if a:kword == 'include' | let g:lsdyna_qfid_lastIncl = qfid | endif

  " finally show me Qf window
  call lsdyna_manager#QfOpen(qfid, 0)

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_manager#QfOpen(qfid, lnum)

  "-----------------------------------------------------------------------------
  " Function opens quick fix window for a:qfid and set cursor on line with
  " item close to cursor position at call time.
  " Arguments:
  " - qfid : qf list id
  " - lnum : line number where to set cursor, if 0 close position is calc.
  " Return:
  " - None
  "-----------------------------------------------------------------------------

  " collect some info used later about qf list
  let qf = getqflist({'id':a:qfid, 'nr':'', 'items':'', 'size':''})

  " take user line position or try to find new one
  if a:lnum > 0
    let pos_lnum = a:lnum
  else

    " default position on the list
    let pos_lnum = 1
    " just before qf window is open I am here
    let lnum = line('.')
    let bufnr = bufnr('%')
    " looking minimal distance between my current position and qf item
    let min = 1.0e+06
    let i = 1
    for item in qf.items
      if item.bufnr == bufnr
        let dist = abs(item.lnum-lnum)
        " if distance is 0 there is no point to continue loop
        if dist == 0
          let pos_lnum = i
          break
        endif
        if dist <= min
          let min = dist
          let pos_lnum = i
        endif
      endif
      let i += 1
    endfor

  endif

  " open qf window
  cclose
  silent execute qf.nr..'chistory'
  "execute 'copen' max([2, min([30, qf.size+1])])
  " qf qindow has minimal size of two lines and max 50% of window height
  execute 'copen' max([2, min([winheight('')/2, qf.size+1])])
  call cursor(pos_lnum, 0)
  call lsdyna_manager#QfSetCursor()

endfunction

"-------------------------------------------------------------------------------

function! lsdyna_manager#QfSetCursor()

  "-----------------------------------------------------------------------------
  " Function to set view for selected kword from qf list.
  " Trigged every time cursor change position in qf window.
  " Take line and buffor number for qf list and set this position in other
  " window.
  " Arguments:
  " - None
  " Return:
  " - None
  "-----------------------------------------------------------------------------

  let qflist = getqflist()

  if empty(qflist)
    return
  endif

  let qf = qflist[line(".")-1]
  " jump to prev window
  wincmd p
  execute 'buffer ' .. qf.bufnr
  " setting filetype might take same time for big files
  if &filetype != 'lsdyna'
    let &filetype='lsdyna'
  endif
  call cursor(qf.lnum, qf.col)
  if foldclosed(qf.lnum) != -1
    normal! zo
  endif
  normal! zz
  wincmd p

endfunction

"-------------------------------------EOF---------------------------------------
