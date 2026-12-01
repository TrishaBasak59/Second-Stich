import bcrypt from 'bcryptjs';
import { Address } from '../models/Address';
import { Notification } from '../models/Notification';
import { RentalBooking } from '../models/RentalBooking';
import { RentalProduct } from '../models/RentalProduct';
import { RepairOrder } from '../models/RepairOrder';
import { RepairService } from '../models/RepairService';
import { User } from '../models/User';

export async function ensureSeedData(): Promise<void> {
  const serviceCount = await RepairService.countDocuments();
  if (serviceCount === 0) {
    await RepairService.insertMany([
      {
        title: 'Alterations & fitting',
        slug: 'alterations-and-fitting',
        category: 'Tailoring',
        garmentTypes: ['Tops', 'Trousers', 'Dresses', 'Outerwear'],
        description:
          'A considered fit makes all the difference. Our repair partners help adjust your garment for comfort and confidence.',
        whatsIncluded: [
          'Waist and side adjustments',
          'Length and sleeve alterations',
          'Fit consultation',
        ],
        basePrice: 250,
        estimatedDays: 3,
        imageUrl: '/uploads/catalog/repair_atelier.jpg',
        isFeatured: true,
        isActive: true,
      },
      {
        title: 'Zip & button replacement',
        slug: 'zip-and-button-replacement',
        category: 'Hardware',
        garmentTypes: ['Tops', 'Trousers', 'Dresses', 'Outerwear'],
        description:
          'Seamless replacement of broken zippers, clasps, and missing mother-of-pearl or horn buttons matched closely to your piece.',
        whatsIncluded: [
          'Color-matched YKK or brass zip installation',
          'Button sourcing & reinforced hand-stitching',
          'Placket & seam reinforcement',
        ],
        basePrice: 120,
        estimatedDays: 2,
        imageUrl: '/uploads/catalog/repair_detail.jpg',
        isFeatured: true,
        isActive: true,
      },
      {
        title: 'Tear & hole repair',
        slug: 'tear-and-hole-repair',
        category: 'Mending',
        garmentTypes: ['Tops', 'Trousers', 'Dresses', 'Outerwear'],
        description:
          'Invisible darning, reinforced patching, and delicate re-weaving to restore torn seams and knitwear.',
        whatsIncluded: [
          'Fine thread matching & micro-darning',
          'Internal stabilizer backing where needed',
          'Steam press finish',
        ],
        basePrice: 180,
        estimatedDays: 3,
        imageUrl: '/uploads/catalog/repair_detail.jpg',
        isFeatured: true,
        isActive: true,
      },
      {
        title: 'Hemming & resizing',
        slug: 'hemming-and-resizing',
        category: 'Tailoring',
        garmentTypes: ['Trousers', 'Dresses', 'Tops'],
        description:
          'Clean blind hems, original denim hems, and proportional resizing so trousers and dresses drape effortlessly.',
        whatsIncluded: [
          'Original-finish or blind-stitch hem',
          'Symmetry & drape check',
          'Pressing & garment bag return',
        ],
        basePrice: 200,
        estimatedDays: 2,
        imageUrl: '/uploads/catalog/repair_atelier.jpg',
        isFeatured: false,
        isActive: true,
      },
      {
        title: 'Garment refresh',
        slug: 'garment-refresh',
        category: 'Care',
        garmentTypes: ['Tops', 'Trousers', 'Dresses', 'Outerwear'],
        description:
          'De-pilling, loose thread trimming, collar & cuff crispness restoration, and eco-friendly steam conditioning.',
        whatsIncluded: [
          'Gentle fabric de-pilling & lint removal',
          'Loose seam securing',
          'Atelier steam conditioning',
        ],
        basePrice: 300,
        estimatedDays: 2,
        imageUrl: '/uploads/catalog/hero_editorial.jpg',
        isFeatured: false,
        isActive: true,
      },
    ]);
  }

  const rentalCount = await RentalProduct.countDocuments();
  if (rentalCount === 0) {
    await RentalProduct.insertMany([
      {
        title: 'Satin evening dress',
        slug: 'satin-evening-dress',
        brand: 'Atelier Noor',
        category: 'Dresses',
        occasion: 'Evening',
        condition: 'MINT',
        description:
          'Fluid bias-cut champagne satin dress crafted for evening receptions and intimate celebrations.',
        careNotes: 'Eco dry-clean included. Avoid sharp jewellery against bias seams.',
        images: ['/uploads/catalog/rental_satin_dress.jpg'],
        sizes: ['XS', 'S', 'M', 'L'],
        pricePerPeriod: 850,
        periodDays: 3,
        cleaningFee: 0,
        securityDeposit: 800,
        isFeatured: true,
        isActive: true,
        ratingAverage: 4.9,
        reviewCount: 18,
      },
      {
        title: 'Tailored occasion suit',
        slug: 'tailored-occasion-suit',
        brand: 'Dhaka Sartorial',
        category: 'Outerwear',
        occasion: 'Wedding',
        condition: 'EXCELLENT',
        description:
          'Warm sand breathable wool-blend two-piece suit with soft-shouldered drape and horn buttons.',
        careNotes: 'Atelier steam and dry-cleaning included after every wear.',
        images: ['/uploads/catalog/rental_occasion_suit.jpg'],
        sizes: ['S', 'M', 'L', 'XL'],
        pricePerPeriod: 1200,
        periodDays: 3,
        cleaningFee: 0,
        securityDeposit: 1200,
        isFeatured: true,
        isActive: true,
        ratingAverage: 4.8,
        reviewCount: 14,
      },
      {
        title: 'Recycled wool scarf',
        slug: 'recycled-wool-scarf',
        brand: 'Knit & Loom',
        category: 'Outerwear',
        occasion: 'Evening',
        condition: 'VERY GOOD',
        description:
          'A timeless layer, carefully selected for comfort and a longer life.',
        careNotes: 'Gently brushed recycled merino. Cleaning included.',
        images: ['/uploads/catalog/rental_wool_scarf.jpg'],
        sizes: ['One Size'],
        pricePerPeriod: 590,
        periodDays: 3,
        cleaningFee: 0,
        securityDeposit: 400,
        isFeatured: true,
        isActive: true,
        ratingAverage: 4.9,
        reviewCount: 22,
      },
      {
        title: 'Linen shirt',
        slug: 'linen-shirt',
        brand: 'SecondStitch Studio',
        category: 'Tops',
        occasion: 'Workwear',
        condition: 'VERY GOOD',
        description:
          'Relaxed ecru European flax linen shirt tailored for warm days and effortless layering.',
        careNotes: 'Cold gentle press included.',
        images: ['/uploads/catalog/rental_linen_shirt.jpg'],
        sizes: ['XS', 'S', 'M', 'L', 'XL'],
        pricePerPeriod: 650,
        periodDays: 3,
        cleaningFee: 0,
        securityDeposit: 500,
        isFeatured: true,
        isActive: true,
        ratingAverage: 4.7,
        reviewCount: 11,
      },
      {
        title: 'Everyday blazer',
        slug: 'everyday-blazer',
        brand: 'SecondStitch Studio',
        category: 'Outerwear',
        occasion: 'Workwear',
        condition: 'EXCELLENT',
        description:
          'Structured taupe single-breasted blazer designed to elevate meetings, gallery openings, and travel.',
        careNotes: 'Professional steam pressing included.',
        images: ['/uploads/catalog/rental_blazer.jpg'],
        sizes: ['S', 'M', 'L'],
        pricePerPeriod: 950,
        periodDays: 3,
        cleaningFee: 0,
        securityDeposit: 900,
        isFeatured: true,
        isActive: true,
        ratingAverage: 4.8,
        reviewCount: 9,
      },
      {
        title: 'Soft knit cardigan',
        slug: 'soft-knit-cardigan',
        brand: 'Knit & Loom',
        category: 'Tops',
        occasion: 'Workwear',
        condition: 'VERY GOOD',
        description:
          'Warm oatmeal ribbed cotton-cashmere cardigan with natural corozo buttons.',
        careNotes: 'Folded storage & gentle wool wash included.',
        images: ['/uploads/catalog/rental_cardigan.jpg'],
        sizes: ['XS', 'S', 'M', 'L'],
        pricePerPeriod: 780,
        periodDays: 3,
        cleaningFee: 0,
        securityDeposit: 600,
        isFeatured: false,
        isActive: true,
        ratingAverage: 4.9,
        reviewCount: 15,
      },
    ]);
  }

  // Seed demo customer and demo tailor accounts only if no users exist yet
  const userCount = await User.countDocuments();
  if (userCount === 0) {
    const demoPasswordHash = await bcrypt.hash('SecondStitch@2026', 12);
    const customer = await User.create({
      fullName: 'Ayesha Rahman',
      email: 'ayesha@secondstitch.app',
      phone: '+880 1711-000111',
      passwordHash: demoPasswordHash,
      role: 'customer',
    });

    await User.create({
      fullName: 'Atelier Tailor',
      email: 'tailor@secondstitch.app',
      phone: '+880 1711-000222',
      passwordHash: demoPasswordHash,
      role: 'tailor',
    });

    const homeAddress = await Address.create({
      user: customer._id,
      label: 'Home',
      recipientName: 'Ayesha Rahman',
      phone: '+880 1711-000111',
      street: 'House 12, Road 4, Dhanmondi',
      area: 'Dhanmondi',
      city: 'Dhaka',
      postalCode: '1205',
      isDefault: true,
    });

    await Address.create({
      user: customer._id,
      label: 'Work',
      recipientName: 'Ayesha Rahman',
      phone: '+880 1711-000111',
      street: 'Level 5, Road 11, Banani',
      area: 'Banani',
      city: 'Dhaka',
      postalCode: '1213',
      isDefault: false,
    });

    const alterationService = await RepairService.findOne({ slug: 'alterations-and-fitting' });
    const hemmingService = await RepairService.findOne({ slug: 'hemming-and-resizing' });
    const satinDress = await RentalProduct.findOne({ slug: 'satin-evening-dress' });

    if (alterationService && hemmingService) {
      await RepairOrder.create({
        orderCode: 'SS-2048',
        user: customer._id,
        service: alterationService._id,
        serviceTitleSnapshot: alterationService.title,
        garmentCategory: 'Tops',
        garmentTitle: 'Linen shirt',
        issueDescription: 'Take in side seams slightly and reinforce top collar button.',
        garmentPhotos: ['/uploads/catalog/rental_linen_shirt.jpg'],
        pickupAddress: {
          label: homeAddress.label,
          recipientName: homeAddress.recipientName,
          phone: homeAddress.phone,
          street: homeAddress.street,
          area: homeAddress.area,
          city: homeAddress.city,
        },
        pickupDate: new Date(Date.now() + 86400000),
        pickupTimeSlot: '10:00 AM - 1:00 PM',
        estimatedPrice: 250,
        pickupFee: 80,
        totalPrice: 330,
        status: 'In Progress',
        timeline: [
          {
            status: 'Pending',
            title: 'Request received',
            note: 'Your repair request is confirmed.',
            timestamp: new Date(Date.now() - 2 * 86400000),
          },
          {
            status: 'Picked Up',
            title: 'Pickup completed',
            note: 'Your garment reached our tailor.',
            timestamp: new Date(Date.now() - 86400000),
          },
          {
            status: 'In Progress',
            title: 'Repair in progress',
            note: 'Careful work is underway.',
            timestamp: new Date(Date.now() - 3600000),
          },
        ],
        paymentMethod: 'cash_on_pickup',
      });

      await RepairOrder.create({
        orderCode: 'SS-2050',
        user: customer._id,
        service: hemmingService._id,
        serviceTitleSnapshot: hemmingService.title,
        garmentCategory: 'Trousers',
        garmentTitle: 'Denim trousers',
        issueDescription: 'Original hem shortening by 1.5 inches.',
        garmentPhotos: ['/uploads/catalog/repair_detail.jpg'],
        pickupAddress: {
          label: homeAddress.label,
          recipientName: homeAddress.recipientName,
          phone: homeAddress.phone,
          street: homeAddress.street,
          area: homeAddress.area,
          city: homeAddress.city,
        },
        pickupDate: new Date(Date.now() - 5 * 86400000),
        pickupTimeSlot: '2:00 PM - 5:00 PM',
        estimatedPrice: 200,
        pickupFee: 80,
        totalPrice: 280,
        status: 'Completed',
        timeline: [
          {
            status: 'Pending',
            title: 'Request received',
            note: 'Your repair request is confirmed.',
            timestamp: new Date(Date.now() - 6 * 86400000),
          },
          {
            status: 'Completed',
            title: 'Completed',
            note: 'Delivered back to your wardrobe.',
            timestamp: new Date(Date.now() - 2 * 86400000),
          },
        ],
        paymentMethod: 'cash_on_pickup',
        paymentStatus: 'Paid',
      });
    }

    if (satinDress) {
      const start = new Date(Date.now() + 4 * 86400000);
      const end = new Date(Date.now() + 7 * 86400000);
      await RentalBooking.create({
        bookingCode: 'SS-2049',
        user: customer._id,
        product: satinDress._id,
        productTitleSnapshot: satinDress.title,
        productImageSnapshot: satinDress.images[0],
        size: 'M',
        startDate: start,
        endDate: end,
        durationDays: 3,
        rentalSubtotal: 850,
        deliveryFee: 80,
        cleaningFee: 0,
        securityDeposit: 800,
        totalAmount: 930,
        deliveryAddress: {
          label: homeAddress.label,
          recipientName: homeAddress.recipientName,
          phone: homeAddress.phone,
          street: homeAddress.street,
          area: homeAddress.area,
          city: homeAddress.city,
        },
        status: 'Confirmed',
        paymentMethod: 'cash_on_delivery',
      });
    }

    await Notification.insertMany([
      {
        user: customer._id,
        title: 'Repair update',
        body: 'Your linen shirt repair is now in progress.',
        type: 'repair_status',
      },
      {
        user: customer._id,
        title: 'Booking confirmed',
        body: 'Your rental booking #SS-2049 has been confirmed.',
        type: 'rental_booking',
      },
      {
        user: customer._id,
        title: 'Pickup scheduled',
        body: 'Your tailor will collect the garment tomorrow.',
        type: 'pickup_scheduled',
        isRead: true,
      },
    ]);
  }
}
