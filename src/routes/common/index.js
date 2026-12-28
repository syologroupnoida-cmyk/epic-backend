import { Router } from 'express';
import authRoutes from './auth.routes.js';
import uploadRoutes from './upload.routes.js';
import healthRoutes from './health.routes.js';
import serviceCatalogRoutes from './serviceCatalog.routes.js';
import cityRoutes from './city.routes.js';
import contactMessageRoutes from './contactMessage.routes.js';
import { listPublicPlans } from '../../controllers/vendorSubscription.controller.js';
import shopRoutes from './shop.routes.js';
import shopCustomerRoutes from './shopCustomer.routes.js';
import notificationRoutes from './notifications.routes.js';

const router = Router();
router.use('/auth', authRoutes);
router.use('/uploads', uploadRoutes);
router.use('/health', healthRoutes);
router.use('/', serviceCatalogRoutes);
router.use('/', cityRoutes);
router.use('/', contactMessageRoutes);
router.get('/subscription-plans', listPublicPlans);
router.use('/', shopRoutes);
// Customer authentication applies only to /shop customer actions. Mounting it
// at '/' would run the CLIENT role check for unrelated /admin and /marketplace URLs.
router.use('/shop', shopCustomerRoutes);
router.use('/notifications', notificationRoutes);
export default router;
