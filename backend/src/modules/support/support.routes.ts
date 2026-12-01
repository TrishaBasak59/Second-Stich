import { Router } from 'express';
import { authenticate } from '../../middleware/auth';
import { validateBody } from '../../middleware/validate';
import { SupportRequest } from '../../models/SupportRequest';
import { createAndDispatchNotification } from '../../services/notificationService';
import { generateOrderCode } from '../../services/orderCodeService';
import { asyncHandler } from '../../utils/asyncHandler';
import { createSupportRequestSchema } from '../../validators/supportValidators';

export const supportRouter = Router();

const FAQ_TOPICS = [
  {
    id: 'faq-repair-flow',
    category: 'repair',
    question: 'How does clothing repair work?',
    answer:
      'Choose a repair service, select your garment category, upload clear photos of the issue, and schedule a Dhaka pickup window. Our partner tailor inspects the piece and confirms the final quote before stitching.',
  },
  {
    id: 'faq-rental-flow',
    category: 'rental',
    question: 'How do rental bookings work?',
    answer:
      'Select your size and occasion dates on any rental garment to check live availability. Once confirmed, we deliver your freshly steamed piece on your start date with professional dry-cleaning included.',
  },
  {
    id: 'faq-pickup-schedule',
    category: 'booking',
    question: 'Can I change my pickup schedule?',
    answer:
      'Yes. You can cancel or request a reschedule before our courier picks up your garment by contacting support with your order code (e.g. #SS-2048).',
  },
  {
    id: 'faq-return-policy',
    category: 'rental',
    question: 'What is the return policy?',
    answer:
      'Simply place your rented garment back in its SecondStitch garment bag on the scheduled return date. No washing is needed—atelier cleaning is included.',
  },
  {
    id: 'faq-contact-tailor',
    category: 'repair',
    question: 'How can I contact my tailor?',
    answer:
      'Submit a support message directly from your repair tracking screen with your order reference. Our Dhaka atelier coordinator will connect you with your assigned tailor.',
  },
];

supportRouter.get('/faqs', (req, res) => {
  const q = typeof req.query.q === 'string' ? req.query.q.trim().toLowerCase() : '';
  const items = q
    ? FAQ_TOPICS.filter(
        (item) =>
          item.question.toLowerCase().includes(q) ||
          item.answer.toLowerCase().includes(q) ||
          item.category.toLowerCase().includes(q)
      )
    : FAQ_TOPICS;

  res.json({ success: true, data: items });
});

supportRouter.get(
  '/requests',
  authenticate,
  asyncHandler(async (req, res) => {
    const requests = await SupportRequest.find({ user: req.user!.userId })
      .sort({ createdAt: -1 })
      .lean();
    res.json({ success: true, data: requests });
  })
);

supportRouter.post(
  '/requests',
  authenticate,
  validateBody(createSupportRequestSchema),
  asyncHandler(async (req, res) => {
    const { subject, category, orderRef, message } = req.body;
    const ticketCode = generateOrderCode('SUP');

    const ticket = await SupportRequest.create({
      ticketCode,
      user: req.user!.userId,
      subject,
      category,
      orderRef,
      message,
      status: 'Open',
    });

    await createAndDispatchNotification({
      userId: req.user!.userId,
      title: 'Support request received',
      body: `Ticket #${ticketCode} has been logged. Our concierge team will respond shortly.`,
      type: 'account',
      referenceId: String(ticket._id),
    });

    res.status(201).json({ success: true, data: ticket });
  })
);
