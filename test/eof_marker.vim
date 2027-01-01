let s:suite = themis#suite('eof_marker')
let s:assert = themis#helper('assert')

function! s:suite.before_each()
  new
  let s:file = tempname()
endfunction

function! s:suite.after_each()
  bwipeout!
  call delete(s:file)
  let g:eof_marker_text = '[EOF]'
endfunction

function! s:markers()
  return prop_list(1, {'end_lnum': -1, 'types': ['EofMarker']})
endfunction

function! s:assert_last()
  call s:assert.equal(map(s:markers(), 'v:val.lnum'), [line('$')])
endfunction

function! s:suite.empty_buffer()
  call s:assert.true(exists('g:eof_marker_loaded'))
  call s:assert_last()
  let marker = s:markers()[0]
  call s:assert.equal(marker.text, '[EOF]')
  call s:assert.equal(marker.text_align, 'below')
  call s:assert.equal(prop_type_get(marker.type).highlight, 'EofMarker')
  call s:assert.equal(getline(1, '$'), [''])
  call s:assert.false(&modified)
  execute 'write' fnameescape(s:file)
  call s:assert.equal(getfsize(s:file), 0)
endfunction

function! s:suite.save_preserves_blank_lines_and_register()
  call writefile(['A', 'B'], s:file)
  execute 'edit' fnameescape(s:file)
  call s:assert.equal(line('$'), 2)
  call append(0, 'X')
  call append(2, '')
  normal! ggyy
  write
  call s:assert.equal(readfile(s:file), ['X', 'A', '', 'B'])
  call s:assert.equal(@", "X\n")
  call s:assert.false(&modified)
  doautocmd TextChanged
  call s:assert_last()
endfunction

function! s:suite.no_final_newline()
  call writefile(['A', 'B'], s:file, 'b')
  execute 'edit' fnameescape(s:file)
  setlocal nofixendofline
  write
  call s:assert.equal(readfile(s:file, 'b'), ['A', 'B'])
endfunction

function! s:suite.edit_undo_redo()
  call append(1, ['A', 'B'])
  doautocmd TextChangedI
  call s:assert_last()
  let &l:undolevels = &l:undolevels
  $delete _
  doautocmd TextChanged
  call s:assert_last()
  undo
  doautocmd TextChanged
  call s:assert.equal(line('$'), 3)
  call s:assert_last()
  redo
  doautocmd TextChanged
  call s:assert.equal(line('$'), 2)
  call s:assert_last()
  call setline('$', 'new')
  doautocmd TextChangedP
  call s:assert_last()
  normal! ggGj
  call s:assert.equal(line('.'), 2)
endfunction

function! s:suite.visibility_per_buffer()
  EofMarkerHide
  execute 'write' fnameescape(s:file)
  new
  try
    call s:assert_last()
    EofMarkerToggle
    call s:assert.equal(s:markers(), [])
    EofMarkerToggle
    call s:assert_last()
  finally
    bwipeout!
  endtry
  doautocmd TextChanged
  call s:assert.equal(s:markers(), [])
  let g:eof_marker_text = 'END'
  EofMarkerShow
  EofMarkerShow
  call s:assert_last()
  call s:assert.equal(s:markers()[0].text, 'END')
  call s:assert.false(&modified)
endfunction

function! s:suite.disabled_by_default()
  let g:eof_marker_enabled = 0
  try
    new
    call s:assert.equal(prop_list(1), [])
    EofMarkerShow
    call s:assert_last()
  finally
    bwipeout!
    let g:eof_marker_enabled = 1
  endtry
endfunction

function! s:suite.special_buffer()
  setlocal buftype=nofile
  doautocmd BufWinEnter
  call s:assert.equal(prop_list(1), [])
endfunction

function! s:suite.insert_before_last_and_append()
  call setline(1, ['A', 'B'])
  doautocmd TextChanged
  call append(0, 'X')
  doautocmd TextChanged
  call s:assert_last()
  call append('$', 'Y')
  doautocmd InsertLeave
  call s:assert_last()
  execute 'write' fnameescape(s:file)
  call s:assert.equal(readfile(s:file), ['X', 'A', 'B', 'Y'])
endfunction
