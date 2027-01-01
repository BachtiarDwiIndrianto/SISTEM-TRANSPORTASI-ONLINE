import { Router } from 'express';
import { createTbdFeatureHandler } from '../../middlewares/gatedFeature.js';
import { createDbHandler } from '../../utils/routeHandler.js';
import { getProfileAward } from '../../services/awardService.js';

export function createAwardsRouter({ authenticate, db }) {
  const router = Router();
  const live = db?.isEnabled?.() === true;
  const handle = createDbHandler(db);

  router.get(
    '/awards/me',
    authenticate,
    live
      ? handle(getProfileAward)
      : createTbdFeatureHandler({
          gateId: 'TD-29, TD-16, TD-21',
          featureName: 'lencana penghargaan SPK pada profil',
        })
  );

  return router;
}
