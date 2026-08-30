"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getSeriesById = exports.getAllSeries = void 0;
const series_service_1 = require("../services/series.service");
const seriesService = new series_service_1.SeriesService();
const getAllSeries = async (_req, res) => {
    try {
        const series = await seriesService.getAllSeries();
        res.status(200).json(series);
    }
    catch (error) {
        res.status(500).json({ error: 'Failed to fetch series' });
    }
};
exports.getAllSeries = getAllSeries;
const getSeriesById = async (req, res) => {
    const id = Number(req.params.id);
    if (Number.isNaN(id)) {
        return res.status(400).json({ error: 'Invalid series id' });
    }
    try {
        const series = await seriesService.getSeriesById(id);
        if (!series) {
            return res.status(404).json({ error: 'Series not found' });
        }
        res.status(200).json({ data: series });
    }
    catch (error) {
        res.status(500).json({ error: 'Failed to fetch series details' });
    }
};
exports.getSeriesById = getSeriesById;
