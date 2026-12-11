module HomeHelper
  # Small read-only picture of a game's board for home page
  def mini_board(state)
    rows, cols = state.board_size
    content_tag(:div, class: "mini-board", style: "grid-template-columns: repeat(#{cols}, 1fr)") do
      safe_join(rows.times.flat_map do |r|
        cols.times.map do |c|
          coord = Coordinate.new(r, c)
          owner = cell_playable?(coord) ? state.cell_owner_at(coord) : nil
          content_tag(:span, class: "mc #{cell_playable?(coord) ? 'dk' : 'lt'}") do
            owner ? content_tag(:i, "", class: owner.to_s.downcase) : "".html_safe
          end
        end
      end)
    end
  end
end
