*------------------------------------------------------------------
*  Program Name: ZHA_MINESWEEPER
*  Date   : 03.09.2025        Author : USERHA-Hakan Arslan
*
*  Comment:
*          Minesweeper implementation in ABAP
*------------------------------------------------------------------
report zha_minesweeper.

" Main Minesweeper Class
class lcl_minesweeper definition create public.
  public section.
    " Main method: converts empty spaces into mine hints
    methods annotate
      importing input         type string_table
      returning value(result) type string_table.

  private section.
    " Single cell structure
    types: begin of s_matrix,
             symbol type char1,   " The cell content: empty, mine, or number
             row    type int1,    " Row index
             col    type int1,    " Column index
           end of s_matrix.

    " Board as hashed table
    types: t_matrix type hashed table of s_matrix with unique key row col.

    " Reference to the board
    data: mr_itab type ref to t_matrix.
    data: mv_row type int1,      " Number of rows
          mv_col type int1.      " Number of columns

    " Helper methods
    methods string_to_char_table
      importing i_input type string_table. " Convert string lines to cell table

    methods calculate. " Count neighboring mines for each empty cell
    methods char_to_string_table
      returning value(r_result) type string_table. " Convert cells back to strings

endclass.

" Implementation
class lcl_minesweeper implementation.

  method annotate.
    mv_row = lines( input ). " Count number of rows

    if mv_row is initial.
      result = value #( ). " Empty input, return empty table
      return.
    endif.

    mv_col = strlen( input[ 1 ] ). " Count number of columns

    if mv_col is initial.
      result = value #( ( `` ) ). " First row empty, return table with empty string
      return.
    endif.

    string_to_char_table( input ). " Convert input strings to cell table
    calculate( ). " Compute mine counts
    result = char_to_string_table( ). " Convert cell table back to string table
  endmethod.

  method string_to_char_table.
    mr_itab = new #( ). " Initialize empty table

    loop at i_input into data(wa). " Loop through each row
      do mv_col times. " Loop through each column
        data(col) = sy-index - 1. " Column offset for string extraction
        insert value #(
                symbol = wa+col(1) " Extract cell character
                row = sy-tabix       " Current row
                col = sy-index       " Current column
         ) into table mr_itab->* .
      enddo.
    endloop.
  endmethod.

  method calculate.
    " Neighbor offsets
    data: dx_tab type standard table of int4,
          dy_tab type standard table of int4.

    dx_tab = value #( ( -1 ) ( 0 ) ( 1 ) ).
    dy_tab = value #( ( -1 ) ( 0 ) ( 1 ) ).

    do mv_row times. " Loop over rows
      data(row) = sy-index.
      do mv_col times. " Loop over columns
        data(col) = sy-index.
        read table mr_itab->* reference into data(wa)
                    with key row = row
                             col = col.
        if wa->symbol = '*'.
          col = col + 1.
          continue. " Skip mine cells
        else.
          data(count) = 0. " Initialize mine counter

          loop at dx_tab into data(dx).
            loop at dy_tab into data(dy).

              if dx = 0 and dy = 0.
                continue. " Skip the cell itself
              endif.

              data(off_r) = wa->row + dx.
              data(off_c) = wa->col + dy.

              if  off_r between 1 and mv_row
              and off_c between 1 and mv_col.
                read table mr_itab->* reference into data(wa2)
                  with key row = off_r
                           col = off_c.
                if wa2->symbol = '*'.
                  count = count + 1. " Increment if neighboring mine
                endif.
              endif.

            endloop.
          endloop.

          if count > 0.
            wa->symbol = count. " Set mine count for the cell
          endif.

        endif.
        col = col + 1.
      enddo.
      col = 1.
      row = row + 1.
    enddo.
  endmethod.

  method char_to_string_table.
    r_result = value string_table(
      for r = 1 until r > mv_row
        ( reduce string(
            init str = ``
            for k = 1 until k > mv_col
            let sym = mr_itab->*[ row = r col = k ]-symbol in
              next str = str && cond #( when sym = space then ' ' else sym ) ) )
        ). " Convert cell table back to string table
  endmethod.

endclass.

" Program execution
start-of-selection.

  data(mayin) = new lcl_minesweeper( ). " Create Minesweeper instance

  cl_demo_output=>display( mayin->annotate(  value #( ( ` *  * ` )
                                                      ( `  *   ` )
                                                      ( `    * ` )
                                                      ( `   * *` )
                                                      ( ` *  * ` )
                                                      ( `      ` ) ) ) ).
