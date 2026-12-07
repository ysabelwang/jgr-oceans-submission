# Code and data for peer review: submission #2026JC024706R

This repository contains the relevant code and data to support the submission of our manuscript *The impact of Gulf Stream warm core rings on shelf water streamer transport in the Northwestern Atlantic* (manuscript 2026JC024706R) to Journal of Geophysical Research: Oceans.
The files contained in this repository are being prepared for archiving in Zenodo and will be given persistent identifiers upon publication.

## Contents

### `code/`
MATLAB scripts.

Files in `matFiles/` are loaded with relative paths (`../matFiles/`). Other input file names (for example `leo_file.mat`, `adt_file.mat`, `gebco_2025_file.nc`) are placeholders for the publicly available data listed under Data sources.

### `matFiles/`
| File | Contents |
|---|---|
| `wcr01_38.mat`, `wcr01_38_underway.mat` | In situ: 38 kHz shipboard ADCP data with interpolated underway measurements during T1 (April 7-8 2023) on cruise AR72-A |
| `wcr02_38.mat`, `wcr02_38_underway.mat` | In situ: 38 kHz shipboard ADCP data with interpolated underway measurements during T2 (April 17 2023) on cruise AR72-A |
| `wcr01_all.mat` | In situ: the same T1 cross-section as `wcr01_38.mat`, including measurements from the 150 and 300 kHz ADCPs |
| `wcr02_all.mat` | In situ: the same T2 cross-section as `wcr02_38.mat`, including measurements from the 150 and 300 kHz ADCPs |
| `model_grid.mat` | Model output: grid of the idealized ROMS simulations |
| `model_output_delrho100.mat` | Model output: more buoyant case |
| `model_output_delrho50.mat` | Model output: less buoyant case |
| `wcr_ellipse.mat` | Warm core ring ellipse fits performed with fit_ellipse |
| `wcr_streamer.mat` | Shelf streamer identification results |

Due to file size limitations, the model output files contain only a subset of the idealized model output: the cross-shelf sections of shelf tracer, ring tracer, and velocity, and the surface tracer fields used in the cross-section analysis.

## Data sources

| Data | Source | DOI |
|---|---|---|
| Daily L4 absolute dynamic topography (multi-year), SEALEVEL_GLO_PHY_L4_MY_008_047 | E.U. Copernicus Marine Service | [10.48670/moi-00148](https://doi.org/10.48670/moi-00148) |
| Daily L4 absolute dynamic topography (near-real-time), SEALEVEL_GLO_PHY_L4_NRT_008_046 | E.U. Copernicus Marine Service | [10.48670/moi-00149](https://doi.org/10.48670/moi-00149) |
| Daily L4 SST, OSTIA, SST_GLO_SST_L4_NRT_OBSERVATIONS_010_001 | E.U. Copernicus Marine Service | [10.48670/moi-00165](https://doi.org/10.48670/moi-00165) |
| Daily L3 SST, ACSPO L3S-LEO v2.81 | NOAA/STAR, via NASA PO.DAAC | [10.5067/GHLDY-3S281](https://doi.org/10.5067/GHLDY-3S281) |
| L3 chlorophyll-a, Ocean Colour CCI v6.0 | ESA CCI, via CEDA | [10.5285/5011d22aae5a4671b0cbc7d05c56c4f0](https://doi.org/10.5285/5011d22aae5a4671b0cbc7d05c56c4f0) |
| Raw in situ data, cruise AR72-A, R/V *Neil Armstrong* | Rolling Deck to Repository (R2R) | [10.7284/910105](https://doi.org/10.7284/910105) |
| Warm core ring trajectories 2021–2023 from Clark Charts | Porter, Gangopadhyay, and Silver (2024), Zenodo | [10.5281/zenodo.10392322](https://doi.org/10.5281/zenodo.10392322) |
| Gridded bathymetry, GEBCO_2023 Grid | GEBCO Compilation Group, via BODC | [10.5285/f98b053b-0cbc-6c23-e053-6c86abc0af7b](https://doi.org/10.5285/f98b053b-0cbc-6c23-e053-6c86abc0af7b) |
| Gridded bathymetry, GEBCO_2025 Grid | GEBCO Compilation Group, via BODC | [10.5285/37c52e96-24ea-67ce-e063-7086abc05f29](https://doi.org/10.5285/37c52e96-24ea-67ce-e063-7086abc05f29) |

### Software
- ROMS/TOMS version 3.7 (Regional Ocean Modeling System), used for the idealized simulations
- [`fit_ellipse`](https://www.mathworks.com/matlabcentral/fileexchange/3215-fit_ellipse), MATLAB Central File Exchange
- [M_Map v1.4o](https://www.eoas.ubc.ca/~rich/map.html)
- [cmocean](https://www.mathworks.com/matlabcentral/fileexchange/57773-cmocean-perceptually-uniform-colormaps)
