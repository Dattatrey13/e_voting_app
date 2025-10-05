import 'package:flutter/material.dart';
import '../models/party_model.dart';

class VoteService {
  // In-memory storage for parties and votes
  // Start with three dummy parties for an out-of-the-box experience
  static final List<PartyModel> _parties = [
    PartyModel(
      id: 'p1',
      name: 'Unity Party',
      symbol: '✊',
      description: 'A party for unity and progress.',
      color: const Color(0xFF3B82F6),
      votes: 0,
    ),
    PartyModel(
      id: 'p2',
      name: 'Green Future',
      symbol: '🌿',
      description: 'Focused on environment and sustainability.',
      color: const Color(0xFF10B981),
      votes: 0,
    ),
    PartyModel(
      id: 'p3',
      name: 'Progress Alliance',
      symbol: '🚀',
      description: 'Innovation and growth for all.',
      color: const Color(0xFFF59E0B),
      votes: 0,
    ),
  ];

  static bool _hasVoted = false;
  static String? _votedPartyId;
  // Group voting session state
  // Make sessions always active by default so group voting UI doesn't need start/end controls
  static bool _sessionActive = true;
  static final Map<String, int> _sessionVotes = {}; // partyId -> votes in current session
  // Notifier to allow UI to react to session lifecycle changes (start/end/commit)
  static final ValueNotifier<int> sessionVersion = ValueNotifier<int>(0);

  // Get all parties
  static List<PartyModel> getParties() {
    return List.from(_parties);
  }

  // Add new party
  static void addParty(PartyModel party) {
    _parties.add(party);
  }

  // Update an existing party (by id)
  static void updateParty(PartyModel updated) {
    final idx = _parties.indexWhere((p) => p.id == updated.id);
    if (idx != -1) {
      _parties[idx] = updated;
    }
  }

  // Delete a party
  static void deleteParty(String id) {
    _parties.removeWhere((p) => p.id == id);
    // Also remove any session votes associated with this party
    _sessionVotes.remove(id);
    // If user voted for this party, clear that state
    if (_votedPartyId == id) {
      _votedPartyId = null;
      _hasVoted = false;
    }
  }

  // Start a group voting session
  static void startSession() {
    // Sessions are always active; keep existing votes when calling startSession
    _sessionActive = true;
    // clear any leftover session votes when starting fresh
    _sessionVotes.clear();
    sessionVersion.value++;
  }

  // End session and commit session votes to main counts
  static void endSession() {
    if (!_sessionActive) return;
    // Commit session votes to main counts
    _sessionVotes.forEach((partyId, count) {
      final idx = _parties.indexWhere((p) => p.id == partyId);
      if (idx != -1) {
        _parties[idx].votes += count;
      }
    });
    _sessionVotes.clear();
    _sessionActive = false;
    sessionVersion.value++;
  }

  // Commit session votes without changing session active flag
  static void commitSessionVotes() {
    _sessionVotes.forEach((partyId, count) {
      final idx = _parties.indexWhere((p) => p.id == partyId);
      if (idx != -1) {
        _parties[idx].votes += count;
      }
    });
    _sessionVotes.clear();
    sessionVersion.value++;
  }

  static bool isSessionActive() => _sessionActive;

  // Cast a vote in the current session (multiple people can vote via one device)
  static bool castSessionVote(String partyId) {
    if (!_sessionActive) return false;
    _sessionVotes[partyId] = (_sessionVotes[partyId] ?? 0) + 1;
    return true;
  }

  static Map<String, int> getSessionVotes() => Map.from(_sessionVotes);

  // Cast vote
  static bool castVote(String partyId) {
    if (_hasVoted) return false;

    final partyIndex = _parties.indexWhere((p) => p.id == partyId);
    if (partyIndex != -1) {
      _parties[partyIndex].votes++;
      _hasVoted = true;
      _votedPartyId = partyId;
      return true;
    }
    return false;
  }

  // Check if user has voted
  static bool hasUserVoted() {
    return _hasVoted;
  }

  // Get voted party ID
  static String? getVotedPartyId() {
    return _votedPartyId;
  }

  // Get total votes
  static int getTotalVotes() {
    return _parties.fold(0, (sum, party) => sum + party.votes);
  }

  // Reset votes (for testing)
  static void resetVotes() {
    _hasVoted = false;
    _votedPartyId = null;
    for (var party in _parties) {
      party.votes = 0;
    }
  }

  // Clears only results (votes) but keeps parties
  static void clearResults() {
    for (var party in _parties) {
      party.votes = 0;
    }
    _hasVoted = false;
    _votedPartyId = null;
    _sessionVotes.clear();
  }

  // Clear all parties and results (useful for resetting the app)
  static void clearAllParties() {
    _parties.clear();
    clearResults();
  }
}
