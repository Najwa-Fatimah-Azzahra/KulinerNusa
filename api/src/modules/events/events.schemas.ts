export const VALID_EVENT_ACTIONS = ['VIEW', 'ROUTE_OPENED', 'FAVORITE', 'REVIEW'] as const;

export type ValidEventAction = (typeof VALID_EVENT_ACTIONS)[number];
