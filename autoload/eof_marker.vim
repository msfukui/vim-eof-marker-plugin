function! eof_marker#setup_buffer() abort
  call eof_marker#refresh()
endfunction

function! eof_marker#refresh() abort
  if &buftype !=# '' || !get(b:, 'eof_marker_enabled', g:eof_marker_enabled)
    if exists('b:eof_marker_line')
      call s:clear()
    endif
    return
  endif

  if empty(prop_type_get('EofMarker'))
    call prop_type_add('EofMarker', {'highlight': 'EofMarker', 'priority': 100})
  endif

  let last = line('$')
  if get(b:, 'eof_marker_line', 0) == last
    let props = prop_list(last, {'types': ['EofMarker']})
    if len(props) == 1 && get(props[0], 'text', '') ==# g:eof_marker_text
      return
    endif
  endif

  call s:clear()
  call prop_add(last, 0, {'type': 'EofMarker', 'text': g:eof_marker_text, 'text_align': 'below'})
  let b:eof_marker_line = last
endfunction

function! s:clear() abort
  if exists('b:eof_marker_line')
    call prop_remove({'type': 'EofMarker', 'all': 1})
    unlet b:eof_marker_line
  endif
endfunction

function! eof_marker#add_eof_marker() abort
  let b:eof_marker_enabled = 1
  call eof_marker#refresh()
endfunction

function! eof_marker#remove_eof_marker() abort
  let b:eof_marker_enabled = 0
  call s:clear()
endfunction

function! eof_marker#toggle() abort
  let b:eof_marker_enabled = !get(b:, 'eof_marker_enabled', g:eof_marker_enabled)
  call eof_marker#refresh()
endfunction
