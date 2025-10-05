import 'package:flutter/material.dart';
import '../services/vote_service.dart';
import '../models/party_model.dart';
import '../widgets/party_card.dart';
import '../core/routes.dart';

class GroupVotingScreen extends StatefulWidget {
  const GroupVotingScreen({Key? key}) : super(key: key);

  @override
  State createState() => _GroupVotingScreenState();
}

class _GroupVotingScreenState extends State<GroupVotingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Voting Session'),
      ),
      body: const GroupVotingBody(),
    );
  }
}

/// A widget that renders the group voting UI without its own Scaffold
class GroupVotingBody extends StatefulWidget {
  const GroupVotingBody({Key? key}) : super(key: key);

  @override
  State createState() => _GroupVotingBodyState();
}

class _GroupVotingBodyState extends State<GroupVotingBody> {
  List<PartyModel> parties = [];

  @override
  void initState() {
    super.initState();
    _load();
    VoteService.sessionVersion.addListener(_load);
  }

  @override
  void dispose() {
    VoteService.sessionVersion.removeListener(_load);
    super.dispose();
  }

  void _load() {
    parties = VoteService.getParties();
    setState(() {});
  }

  void _addVote(String partyId) {
    VoteService.castSessionVote(partyId);
    _load();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vote added')),
    );
  }

  void _onEditParty(PartyModel party) async {
    final result = await Navigator.pushNamed(context, Routes.createParty, arguments: party);
    if (result == true) _load();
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
      _load();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Party deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionVotes = VoteService.getSessionVotes();

    return RefreshIndicator(
      onRefresh: () async {
        VoteService.startSession();
        _load();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session reset')));
        return Future.value();
      },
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
              _load();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vote added')));
            },
            onEdit: () => _onEditParty(p),
            onDelete: () => _onDeleteParty(p),
          );
        },
      ),
    );
  }
}
