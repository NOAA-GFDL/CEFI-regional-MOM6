import sys
from pathlib import Path

import xarray as xr
from mom6.mom6_module.mom6_ild import IsothermalLayerDepth


def main(
    ds_static: xr.Dataset, ds_tos: xr.Dataset, ds_thetao: xr.Dataset, f_out: Path
) -> None:
    # da_lon = ds_static['geolon']
    # da_lat = ds_static['geolat']
    da_bottom = ds_static['deptho']
    da_z = ds_thetao['z_l']
    ild_obj = IsothermalLayerDepth(
        da_sst=ds_tos['tos'],
        da_thetao=ds_thetao['thetao'],
        da_depth=da_z,
        da_bottom_depth=da_bottom,
        ild_temp_offset=0.5,
        depth_dim_name='z_l',
    )
    ds_ild = ild_obj.calculate_ild()
    for v in ['average_T1', 'average_T2', 'average_DT', 'time_bnds']:
        if v in ds_tos:
            ds_ild[v] = ds_tos[v]
    ds_ild.to_netcdf(f_out, unlimited_dims='time')


if __name__ == '__main__':
    dir_in = Path(sys.argv[1])
    date_ymd = sys.argv[2]
    dir_out = Path(sys.argv[3])
    f_static = dir_in / f'{date_ymd}.ocean_static.nc'
    f_tos = dir_in / f'{date_ymd}.ocean_month.nc'
    f_thetao = dir_in / f'{date_ymd}.ocean_month_z.nc'
    f_out = dir_out / f'{date_ymd}.ocean_month_refined.nc'
    with (
        xr.open_dataset(f_static) as ds_static,
        xr.open_dataset(f_tos) as ds_tos,
        xr.open_dataset(f_thetao) as ds_thetao,
    ):
        main(ds_static, ds_tos, ds_thetao, f_out)
