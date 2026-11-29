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

function! parser#kword#Kword() dict

  "-----------------------------------------------------------------------------
  " Class:
  "   General representation of any keyword.
  " Inherits:
  "   Keyword class.
  " Returns:
  "   List of parts base on keyword object.
  " Members:
  " - self.xxxx  : inherit from parent class
  " - self.id    : kword id
  " - self.title : kword title
  " Methods:
  " - self.xxxx  : inherit from parent class
  " - self.Qf()  : set quickfix dictionary
  " - self.Tag() : set tag file line
  "-----------------------------------------------------------------------------

  " members and methods starting with '_' will not be inherit
  call filter(self, 'v:key[0] != "_"')

  " new members
  let self.id     = 0
  let self.title  = ''
  let self.qftype = 'U'

  return [self]

endfunction

"-------------------------------------EOF---------------------------------------
