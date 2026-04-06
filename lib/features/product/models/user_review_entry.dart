/// Full review row for [ProductReviewsScreen] / [TUserReviewCard].
class UserReviewEntry {
  const UserReviewEntry({
    required this.userName,
    required this.rating,
    required this.dateLabel,
    required this.comment,
    this.avatarAsset,
    this.companyReply,
    this.companyReplyDate,
  });

  final String userName;
  final double rating;
  final String dateLabel;
  final String comment;
  final String? avatarAsset;
  final String? companyReply;
  final String? companyReplyDate;
}
