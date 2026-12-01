export interface CreateReviewInput {
  placeId: string;
  userId: string;
  rating: number;
  comment?: string;
  photoUrls: string[];
}

export interface UpdateReviewInput {
  reviewId: string;
  userId: string;
  rating?: number;
  comment?: string;
  newPhotoUrls: string[];
}
