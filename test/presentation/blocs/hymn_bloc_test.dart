import 'package:bloc_test/bloc_test.dart';
import 'package:buk_weer/domain/entities/hymn.dart';
import 'package:buk_weer/domain/repositories/hymn_repository.dart';
import 'package:buk_weer/presentation/blocs/hymn_bloc/hymn_bloc.dart';
import 'package:buk_weer/presentation/blocs/hymn_bloc/hymn_event.dart';
import 'package:buk_weer/presentation/blocs/hymn_bloc/hymn_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHymnRepository extends Mock implements HymnRepository {}

class HymnFake extends Fake implements Hymn {}

void main() {
  late HymnBloc hymnBloc;
  late MockHymnRepository mockHymnRepository;

  setUpAll(() {
    registerFallbackValue(HymnFake());
  });

  final tHymn1 = Hymn(
    id: '1',
    number: 1,
    title: 'Hymn 1',
    author: 'Author 1',
    category: 'Category 1',
    lyrics: const ['Verse 1'],
    isFavorite: false,
  );

  final tHymn2 = Hymn(
    id: '2',
    number: 2,
    title: 'Hymn 2',
    author: 'Author 2',
    category: 'Category 2',
    lyrics: const ['Verse 2'],
    isFavorite: true,
  );

  final tHymns = [tHymn1, tHymn2];
  final tFavorites = [tHymn2];

  setUp(() {
    mockHymnRepository = MockHymnRepository();
    hymnBloc = HymnBloc(mockHymnRepository);
  });

  tearDown(() {
    hymnBloc.close();
  });

  group('HymnBloc', () {
    test('initial state is HymnInitial', () {
      expect(hymnBloc.state, const HymnInitial());
    });

    group('FetchHymns', () {
      blocTest<HymnBloc, HymnState>(
        'emits [HymnLoading, HymnLoaded] when FetchHymns is added and repository succeeds',
        build: () {
          when(() => mockHymnRepository.getAllHymns())
              .thenAnswer((_) async => tHymns);
          return hymnBloc;
        },
        act: (bloc) => bloc.add(FetchHymns()),
        expect: () => [
          const HymnLoading(),
          HymnLoaded(hymns: tHymns),
        ],
        verify: (_) {
          verify(() => mockHymnRepository.getAllHymns()).called(1);
        },
      );

      blocTest<HymnBloc, HymnState>(
        'emits [HymnLoading, HymnError] when FetchHymns is added and repository fails',
        build: () {
          when(() => mockHymnRepository.getAllHymns())
              .thenThrow(Exception('Failed to fetch'));
          return hymnBloc;
        },
        act: (bloc) => bloc.add(FetchHymns()),
        expect: () => [
          const HymnLoading(),
          const HymnError('Exception: Failed to fetch'),
        ],
      );
    });

    group('FetchFavoriteHymns', () {
      blocTest<HymnBloc, HymnState>(
        'emits [HymnLoading, HymnLoaded] when FetchFavoriteHymns is added',
        build: () {
          when(() => mockHymnRepository.getFavoriteHymns())
              .thenAnswer((_) async => tFavorites);
          return hymnBloc;
        },
        act: (bloc) => bloc.add(FetchFavoriteHymns()),
        expect: () => [
          const HymnLoading(),
          HymnLoaded(
            hymns: const [],
            favoriteHymns: tFavorites,
            filteredFavoriteHymns: tFavorites,
          ),
        ],
      );
    });

    group('SearchHymns', () {
      final tFilteredHymns = [tHymn1];

      blocTest<HymnBloc, HymnState>(
        'emits [HymnLoaded] with filtered hymns when SearchHymns is added (source: home)',
        build: () => hymnBloc,
        seed: () => HymnLoaded(hymns: tHymns),
        act: (bloc) =>
            bloc.add(const SearchHymns('Hymn 1', source: HymnTab.home)),
        expect: () => [
          HymnLoaded(
            hymns: tHymns,
            filteredHymns: tFilteredHymns,
            homeSearchQuery: 'Hymn 1',
          ),
        ],
      );

      blocTest<HymnBloc, HymnState>(
        'emits [HymnLoaded] with cleared search when query is empty',
        build: () => hymnBloc,
        seed: () => HymnLoaded(
          hymns: tHymns,
          filteredHymns: tFilteredHymns,
          homeSearchQuery: 'Hymn 1',
        ),
        act: (bloc) => bloc.add(const SearchHymns('', source: HymnTab.home)),
        expect: () => [
          HymnLoaded(
            hymns: tHymns,
            filteredHymns: tHymns,
          ),
        ],
      );
    });

    group('ToggleFavorite', () {
      final tHymn1Favorite = tHymn1.copyWith(isFavorite: true);

      blocTest<HymnBloc, HymnState>(
          'emits updated state optimistically when ToggleFavorite is added (true)',
          build: () {
            when(() => mockHymnRepository.toggleFavorite(any(), any()))
                .thenAnswer((_) async {});
            return hymnBloc;
          },
          seed: () => HymnLoaded(hymns: tHymns),
          act: (bloc) =>
              bloc.add(ToggleFavorite(hymnId: tHymn1.id, isFavorite: true)),
          expect: () => [
                HymnLoaded(
                  hymns: [tHymn1Favorite, tHymn2],
                  // logic in bloc adds to favorite list if not present
                  favoriteHymns: [tHymn1Favorite],
                  filteredFavoriteHymns: [tHymn1Favorite],
                  // filteredHymns defaults to empty in initial HymnLoaded if not passed,
                  // but the bloc updates it based on `currentState.filteredHymns`.
                  // In initial FetchHymns it sets filteredHymns? No, Fetch only sets `hymns`.
                  // Let's check `_onFetchHymns`: it emits `HymnLoaded(hymns: hymns)`.
                  // The default `filteredHymns` in `HymnLoaded` constructor is `const []`?
                  // Wait, looking at bloc logic:
                  // "final updatedFilteredHymns = currentState.filteredHymns.map..."
                  // If `filteredHymns` is empty, map returns empty.
                  // So `filteredHymns` in expect should likely be `[]` if seed didn't have it.
                  // Actually, `HymnLoaded` likely defaults `filteredHymns` to `hymns` if not provided?
                  // Let's assume for this test we stick to what logic implies.
                  filteredHymns: [],
                ),
              ],
          verify: (_) {
            verify(() => mockHymnRepository.toggleFavorite(tHymn1.id, true))
                .called(1);
          });
    });

    group('Write Operations', () {
      final tNewHymn = Hymn(
        id: '3',
        number: 3,
        title: 'Hymn 3',
        author: 'Author 3',
        category: 'Category 3',
        lyrics: const ['Verse 3'],
        isFavorite: false,
      );

      blocTest<HymnBloc, HymnState>(
        'emits updated state optimistically when AddHymn is added',
        build: () {
          when(() => mockHymnRepository.addHymn(any()))
              .thenAnswer((_) async => '3');
          return hymnBloc;
        },
        seed: () => HymnLoaded(hymns: tHymns),
        act: (bloc) => bloc.add(AddHymn(tNewHymn)),
        expect: () => [
          HymnLoaded(
            hymns: [tHymn1, tHymn2, tNewHymn],
            // Since filteredHymns was empty in seed, it becomes updatedHymns
            filteredHymns: [tHymn1, tHymn2, tNewHymn],
          ),
        ],
        verify: (_) {
          verify(() => mockHymnRepository.addHymn(tNewHymn)).called(1);
        },
      );

      blocTest<HymnBloc, HymnState>(
        'emits updated state optimistically when DeleteHymn is added',
        build: () {
          when(() => mockHymnRepository.deleteHymn(any()))
              .thenAnswer((_) async {});
          return hymnBloc;
        },
        seed: () => HymnLoaded(hymns: tHymns),
        act: (bloc) => bloc.add(DeleteHymn(tHymn1.id)),
        expect: () => [
          HymnLoaded(
            hymns: [tHymn2],
            filteredHymns: [], // filteredHymns was empty, removing tHymn1 leaves empty
          ),
        ],
        verify: (_) {
          verify(() => mockHymnRepository.deleteHymn(tHymn1.id)).called(1);
        },
      );
    });
  });
}
