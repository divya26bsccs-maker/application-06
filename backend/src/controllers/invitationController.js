const {
  createInvitation,
  listInvitations,
  acceptInvitation,
} = require('../services/invitationService');

async function create(req, res, next) {
  try {
    const invitation = await createInvitation({
      householdId: req.user.householdId,
      invitedBy: req.user.id,
      email: req.body?.email,
    });
    res.status(201).json({ success: true, data: invitation });
  } catch (err) {
    next(err);
  }
}

async function list(req, res, next) {
  try {
    const invitations = await listInvitations(req.user.householdId);
    res.status(200).json({ success: true, data: invitations });
  } catch (err) {
    next(err);
  }
}

async function accept(req, res, next) {
  try {
    const result = await acceptInvitation({
      token: req.body?.token,
      userId: req.user.id,
    });
    res.status(200).json({ success: true, data: result });
  } catch (err) {
    next(err);
  }
}

module.exports = { create, list, accept };
