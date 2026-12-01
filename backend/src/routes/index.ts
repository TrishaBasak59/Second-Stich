import { Router } from 'express';
import { addressesRouter } from '../modules/addresses/addresses.routes';
import { authRouter } from '../modules/auth/auth.routes';
import { bookingsRouter } from '../modules/bookings/bookings.routes';
import { notificationsRouter } from '../modules/notifications/notifications.routes';
import { rentalsRouter } from '../modules/rentals/rentals.routes';
import { repairsRouter } from '../modules/repairs/repairs.routes';
import { reviewsRouter } from '../modules/reviews/reviews.routes';
import { servicesRouter } from '../modules/services/services.routes';
import { supportRouter } from '../modules/support/support.routes';
import { usersRouter } from '../modules/users/users.routes';
import { wishlistRouter } from '../modules/wishlist/wishlist.routes';

export const apiRouter = Router();

apiRouter.use('/auth', authRouter);
apiRouter.use('/users', usersRouter);
apiRouter.use('/addresses', addressesRouter);
apiRouter.use('/services', servicesRouter);
apiRouter.use('/repairs', repairsRouter);
apiRouter.use('/rentals', rentalsRouter);
apiRouter.use('/bookings', bookingsRouter);
apiRouter.use('/wishlist', wishlistRouter);
apiRouter.use('/reviews', reviewsRouter);
apiRouter.use('/notifications', notificationsRouter);
apiRouter.use('/support', supportRouter);
