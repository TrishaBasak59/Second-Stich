import mongoose from 'mongoose';
import request from 'supertest';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { createApp } from '../src/createApp';
import { ensureSeedData } from '../src/utils/seedData';

const TEST_DB_URI = 'mongodb://127.0.0.1:27017/secondstitch_test';

describe('SecondStitch REST API Integration Tests', () => {
  const app = createApp();
  let accessToken = '';
  let refreshToken = '';
  let addressId = '';
  let serviceId = '';
  let rentalId = '';
  let repairOrderId = '';
  let bookingId = '';

  beforeAll(async () => {
    await mongoose.connect(TEST_DB_URI);
    await mongoose.connection.dropDatabase();
    await ensureSeedData();
  });

  afterAll(async () => {
    await mongoose.connection.dropDatabase();
    await mongoose.disconnect();
  });

  it('GET /health returns ok', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.status).toBe('ok');
  });

  it('registers, logs in, and refreshes JWT tokens', async () => {
    const email = `customer_${Date.now()}@example.com`;
    const reg = await request(app).post('/api/auth/register').send({
      fullName: 'Nadia Karim',
      email,
      password: 'Password@123',
      phone: '+8801700000000',
    });

    expect(reg.status).toBe(201);
    expect(reg.body.data.accessToken).toBeTruthy();
    expect(reg.body.data.refreshToken).toBeTruthy();

    const login = await request(app).post('/api/auth/login').send({
      email,
      password: 'Password@123',
    });
    expect(login.status).toBe(200);
    accessToken = login.body.data.accessToken;
    refreshToken = login.body.data.refreshToken;

    const refreshed = await request(app).post('/api/auth/refresh').send({ refreshToken });
    expect(refreshed.status).toBe(200);
    accessToken = refreshed.body.data.accessToken;
    refreshToken = refreshed.body.data.refreshToken;
  });

  it('prevents unauthenticated access to private endpoints', async () => {
    const res = await request(app).get('/api/users/me');
    expect(res.status).toBe(401);
  });

  it('updates profile and creates an address', async () => {
    const updateRes = await request(app)
      .put('/api/users/me')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ fullName: 'Nadia K. Rahman', phone: '+8801711223344' });
    expect(updateRes.status).toBe(200);
    expect(updateRes.body.data.fullName).toBe('Nadia K. Rahman');

    const addrRes = await request(app)
      .post('/api/addresses')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        label: 'Home',
        recipientName: 'Nadia K. Rahman',
        phone: '+8801711223344',
        street: 'House 12, Road 4',
        area: 'Dhanmondi',
        city: 'Dhaka',
      });
    expect(addrRes.status).toBe(201);
    addressId = addrRes.body.data._id;
  });

  it('searches services and creates a repair order', async () => {
    const servicesRes = await request(app).get('/api/services?q=Alterations');
    expect(servicesRes.status).toBe(200);
    expect(servicesRes.body.data.length).toBeGreaterThan(0);
    serviceId = servicesRes.body.data[0]._id;

    const createRepair = await request(app)
      .post('/api/repairs')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        serviceId,
        garmentCategory: 'Tops',
        garmentTitle: 'White Linen Shirt',
        issueDescription: 'Left sleeve cuff stitching is loose and needs fitting.',
        garmentPhotos: ['/uploads/catalog/rental_linen_shirt.png'],
        addressId,
        pickupDate: new Date(Date.now() + 86400000).toISOString(),
        pickupTimeSlot: '10:00 AM - 1:00 PM',
        paymentMethod: 'cash_on_pickup',
      });
    expect(createRepair.status).toBe(201);
    expect(createRepair.body.data.totalPrice).toBe(createRepair.body.data.estimatedPrice + 80);
    repairOrderId = createRepair.body.data._id;
  });

  it('checks rental availability, creates booking, and blocks double booking', async () => {
    const rentalsRes = await request(app).get('/api/rentals?occasion=Evening');
    expect(rentalsRes.status).toBe(200);
    expect(rentalsRes.body.data.length).toBeGreaterThan(0);
    rentalId = rentalsRes.body.data[0]._id;
    const size = rentalsRes.body.data[0].sizes[0];

    const startDate = new Date(Date.now() + 10 * 86400000).toISOString();
    const endDate = new Date(Date.now() + 13 * 86400000).toISOString();

    const avail = await request(app)
      .post(`/api/rentals/${rentalId}/availability`)
      .send({ size, startDate, endDate });
    expect(avail.status).toBe(200);
    expect(avail.body.data.available).toBe(true);

    const book = await request(app)
      .post('/api/bookings')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        productId: rentalId,
        size,
        startDate,
        endDate,
        addressId,
        paymentMethod: 'cash_on_delivery',
      });
    expect(book.status).toBe(201);
    bookingId = book.body.data._id;

    // Attempt overlapping double booking
    const doubleBook = await request(app)
      .post('/api/bookings')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        productId: rentalId,
        size,
        startDate,
        endDate,
        addressId,
        paymentMethod: 'cash_on_delivery',
      });
    expect(doubleBook.status).toBe(409);
    expect(doubleBook.body.error.code).toBe('RENTAL_UNAVAILABLE');
  });

  it('toggles wishlist, fetches notifications, and logs support ticket', async () => {
    const toggleOn = await request(app)
      .post('/api/wishlist/toggle')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ itemType: 'rental', rentalProductId: rentalId });
    expect(toggleOn.status).toBe(201);
    expect(toggleOn.body.data.saved).toBe(true);

    const listWish = await request(app)
      .get('/api/wishlist')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(listWish.status).toBe(200);
    expect(listWish.body.data.length).toBe(1);

    const notifRes = await request(app)
      .get('/api/notifications')
      .set('Authorization', `Bearer ${accessToken}`);
    expect(notifRes.status).toBe(200);
    expect(notifRes.body.data.length).toBeGreaterThanOrEqual(2);

    const supportRes = await request(app)
      .post('/api/support/requests')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({
        subject: 'Question about pickup timing',
        category: 'repair',
        orderRef: repairOrderId,
        message: 'Could the courier call 15 minutes before arrival?',
      });
    expect(supportRes.status).toBe(201);
    expect(bookingId).toBeTruthy();
  });

  it('logs out and revokes refresh token', async () => {
    const logoutRes = await request(app)
      .post('/api/auth/logout')
      .set('Authorization', `Bearer ${accessToken}`)
      .send({ refreshToken });
    expect(logoutRes.status).toBe(200);

    const reuseRefresh = await request(app).post('/api/auth/refresh').send({ refreshToken });
    expect(reuseRefresh.status).toBe(401);
  });
});
