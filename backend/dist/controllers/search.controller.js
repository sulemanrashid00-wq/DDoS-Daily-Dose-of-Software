"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.searchPosts = void 0;
const database_1 = __importDefault(require("../config/database"));
const searchPosts = async (req, res) => {
    const query = req.query.q;
    if (!query || query.trim() === '') {
        return res.status(200).json({ posts: [] });
    }
    try {
        const searchTerm = `%${query.trim()}%`;
        const result = await database_1.default.query(`SELECT p.id, p.title, p.content, p.read_time_minutes AS "readTimeMinutes",
              p.created_at AS "createdAt", s.category
       FROM posts p
       JOIN series s ON s.id = p.series_id
       WHERE p.title ILIKE $1 OR p.content ILIKE $1 OR s.category ILIKE $1
       ORDER BY p.created_at DESC`, [searchTerm]);
        res.status(200).json({ posts: result.rows });
    }
    catch (error) {
        res.status(500).json({ error: 'Search failed' });
    }
};
exports.searchPosts = searchPosts;
