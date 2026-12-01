import { Request, Response } from 'express';
import { VALID_EVENT_ACTIONS, ValidEventAction } from './events.schemas';
import * as eventsService from './events.service';

export async function recordEvent(req: Request, res: Response) {
  const userId = (req as any).user.id;
  const { placeId, action } = req.body;

  if (!placeId || !action) return res.status(400).json({ error: 'placeId dan action wajib diisi' });
  if (!VALID_EVENT_ACTIONS.includes(action)) {
    return res.status(400).json({ error: 'action tidak valid' });
  }

  const result = await eventsService.recordEvent(userId, placeId, action as ValidEventAction);
  if ('notFound' in result) return res.status(404).json({ error: 'Tempat tidak ditemukan' });

  return res.status(201).json(result.event);
}

export async function getHistory(req: Request, res: Response) {
  const userId = (req as any).user.id;
  const events = await eventsService.getHistory(userId);
  return res.json(events);
}
