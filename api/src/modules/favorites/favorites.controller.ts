import { Request, Response } from 'express';
import * as favoritesService from './favorites.service';

export async function listFavorites(req: Request, res: Response) {
  const userId = (req as any).user.id;
  const places = await favoritesService.listFavorites(userId);
  res.json(places);
}

export async function addFavorite(req: Request, res: Response) {
  const userId = (req as any).user.id;
  const { placeId } = req.params;
  const result = await favoritesService.addFavorite(userId, placeId);
  if ('notFound' in result) {
    return res.status(404).json({ error: 'Tempat tidak ditemukan' });
  }
  return res.json({ favorited: true });
}

export async function removeFavorite(req: Request, res: Response) {
  const userId = (req as any).user.id;
  const { placeId } = req.params;
  await favoritesService.removeFavorite(userId, placeId);
  return res.json({ favorited: false });
}
