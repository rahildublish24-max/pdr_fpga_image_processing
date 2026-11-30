# Reconfigurable partition floorplan (Pblock for the filter).
# If Vivado saved your own pblock XDC, use that file instead of this one.
create_pblock pblock_rp
add_cells_to_pblock [get_pblocks pblock_rp] [get_cells [list core/processing_system/filter_pipeline/filter_system/rp_inst]]
resize_pblock [get_pblocks pblock_rp] -add {SLICE_X32Y50:SLICE_X43Y99}
set_property SNAPPING_MODE ON [get_pblocks pblock_rp]
