import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/routes.dart';
import '../models/party_model.dart';
import '../services/vote_service.dart';
import '../widgets/party_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<PartyModel> parties = [];
  bool hasVoted = false;
  String? votedPartyId;
  int _selectedIndex = 0; // 0 = Individual, 1 = Group

  @override
  void initState() {
    super.initState();
    _loadData();
    // listen to session changes
    VoteService.sessionVersion.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    VoteService.sessionVersion.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    // reload data when session commits/starts/ends
    _loadData();
  }

  void _loadData() {
    setState(() {
      parties = VoteService.getParties();
      hasVoted = VoteService.hasUserVoted();
      votedPartyId = VoteService.getVotedPartyId();
    });
  }

  void _onEditParty(PartyModel party) async {
    final result = await Navigator.pushNamed(context, Routes.createParty, arguments: party);
    if (result == true) _loadData();
  }

  void _onDeleteParty(PartyModel party) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete Party'),
        content: Text('Are you sure you want to delete ${party.name}? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      VoteService.deleteParty(party.id);
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Party deleted')));
    }
  }

  void _showVoteConfirmation(PartyModel party) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirm Your Vote'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: party.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text(party.symbol, style: const TextStyle(fontSize: 40)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          party.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          party.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Are you sure you want to vote for ${party.name}? This action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (_selectedIndex == 0) {
                // Individual vote (one-time)
                _confirmVote(party.id);
              } else {
                // Group/session vote
                VoteService.castSessionVote(party.id);
                _loadData();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: party.color,
              foregroundColor: Colors.white,
            ),
            child: Text(_selectedIndex == 0 ? 'Confirm Vote' : 'Add to Session'),
          ),
        ],
      ),
    );
  }

  void _confirmVote(String partyId) {
    final success = VoteService.castVote(partyId);
    if (success) {
      Navigator.pushNamed(context, Routes.thankYou).then((_) => _loadData());
    }
  }

  Future<void> _refresh() async {
    // Reset session votes and reload UI to initial session state
    VoteService.startSession();
    _loadData();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session reset')));
    return Future.value();
  }

  // session lifecycle methods removed; sessions are always active

  Widget _buildIndividual() {
    return Column(
      children: [
        if (hasVoted)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              border: Border.all(color: AppColors.success, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.success, size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'You have already voted',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Your vote has been securely recorded',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: parties.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.how_to_vote_outlined, size: 86, color: Colors.grey),
                            const SizedBox(height: 12),
                            const Text('No parties created yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.add_circle_outline),
                              label: const Text('Add your first party'),
                              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                              onPressed: () => Navigator.pushNamed(context, Routes.createParty).then((_) => _loadData()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: parties.length,
                    itemBuilder: (context, index) {
                      final party = parties[index];
                      return PartyCard(
                        party: party,
                        hasVoted: hasVoted,
                        isVotedParty: votedPartyId == party.id,
                        onVote: () => _showVoteConfirmation(party),
                        onEdit: () => _onEditParty(party),
                        onDelete: () => _onDeleteParty(party),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroup() {
    final sessionVotes = VoteService.getSessionVotes();
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Group Session Active', style: TextStyle(fontWeight: FontWeight.bold)),
              // Sessions are always active; no start/end button
              const SizedBox.shrink(),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: parties.length,
              itemBuilder: (context, index) {
                final p = parties[index];
                final sVotes = sessionVotes[p.id] ?? 0;
                return PartyCard(
                  party: p,
                  hasVoted: false,
                  isVotedParty: false,
                  onVote: () {},
                  sessionVotes: sVotes,
                  onSessionVote: () {
                    VoteService.castSessionVote(p.id);
                    _loadData();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vote added to session')));
                  },
                  onEdit: () => _onEditParty(p),
                  onDelete: () => _onDeleteParty(p),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Single Scaffold owning appBar and bottom navigation
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('\ud83d\uddf3\ufe0f', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            const Text('VoteHub'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              Navigator.pushNamed(context, Routes.createParty)
                  .then((_) => _loadData());
            },
            tooltip: 'Create Party',
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              // Commit current session votes before showing results
              VoteService.commitSessionVotes();
              Navigator.pushNamed(context, Routes.results).then((_) => _loadData());
            },
            tooltip: 'View Results',
          ),
          // Session actions are auto-managed when switching to the Group tab.
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F9FF), Color(0xFFE0E7FF)],
          ),
        ),
        child: _selectedIndex == 0 ? _buildIndividual() : _buildGroup(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) {
          if (_selectedIndex != i) {
            // entering Group tab -> ensure session active
            if (i == 1 && !VoteService.isSessionActive()) {
              VoteService.startSession();
            }
          }
          setState(() => _selectedIndex = i);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Individual'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Group'),
        ],
      ),
    );
  }
}