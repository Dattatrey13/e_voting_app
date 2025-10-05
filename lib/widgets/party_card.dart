import 'dart:io';
import 'package:flutter/material.dart';
import '../models/party_model.dart';
import '../core/constants/app_colors.dart';

class PartyCard extends StatelessWidget {
  final PartyModel party;
  final bool hasVoted;
  final bool isVotedParty;
  final VoidCallback onVote;
  final int? sessionVotes;
  final VoidCallback? onSessionVote;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PartyCard({
    Key? key,
    required this.party,
    required this.hasVoted,
    required this.isVotedParty,
    required this.onVote,
    this.sessionVotes,
    this.onEdit,
    this.onDelete,
    this.onSessionVote,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: isVotedParty ? 8 : 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: isVotedParty
            ? BorderSide(color: AppColors.success, width: 3)
            : BorderSide.none,
      ),
      child: Stack(
        children: [
          // 🗑 Delete Button at top-right
          if (onDelete != null)
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(
                  Icons.delete_forever,
                  size: 22,
                  color: Colors.redAccent,
                ),
                onPressed: onDelete,
                tooltip: 'Delete',
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🖼 Party Image / Symbol
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: party.color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: party.imagePath != null
                        ? ClipOval(
                      child: Image.file(
                        File(party.imagePath!),
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    )
                        : Text(
                      party.symbol,
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // 📝 Text & Buttons Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 📝 Title
                      Text(
                        party.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // 📄 Description
                      Text(
                        party.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 🗳 Voting section + ✏️ Edit button next to it
                      if (isVotedParty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, color: Colors.white, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Your Vote',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // If sessionVotes provided, render session vote button instead of individual vote
                            if (sessionVotes != null && onSessionVote != null) ...[
                              ElevatedButton(
                                onPressed: onSessionVote,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: party.color,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.group, size: 20),
                                    const SizedBox(width: 8),
                                    const Text('Add Vote', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  ],
                                ),
                              ),
                              // const SizedBox(width: 12),
                              // session votes badge
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),

                              ),
                            ] else ...[
                              ElevatedButton(
                                onPressed: hasVoted ? null : onVote,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: hasVoted ? Colors.grey[300] : party.color,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: hasVoted ? 0 : 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      hasVoted ? Icons.lock : Icons.how_to_vote,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      hasVoted ? 'Voting Closed' : 'Vote Now',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // ✏️ Edit button right next to the voting button
                            if (onEdit != null) ...[
                              const SizedBox(width: 15),
                              IconButton(
                                icon: const Icon(Icons.edit, size: 20),
                                onPressed: onEdit,
                                tooltip: 'Edit',
                              ),
                            ],
                          ],
                        ),
                    ],
                  ),
                )

              ],
            ),
          ),
        ],
      ),
    );
  }
}
