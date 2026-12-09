import '../features/auth/data/repositories/in_memory_auth_repository.dart';
import '../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../features/auth/domain/usecases/register_account.dart';
import '../features/auth/domain/usecases/sign_in.dart';
import '../core/data/firestore_public_data.dart';
import '../features/market/data/repositories/firestore_market_repository.dart';
import '../features/market/domain/usecases/get_market_sectors.dart';
import '../features/market/presentation/viewmodels/market_viewmodel.dart';
import '../features/map/data/repositories/in_memory_map_repository.dart';
import '../features/map/domain/usecases/get_market_map.dart';
import '../features/map/presentation/viewmodels/map_viewmodel.dart';
import '../features/community/data/repositories/in_memory_community_repository.dart';
import '../features/community/domain/usecases/add_comment.dart';
import '../features/community/domain/usecases/add_community_message.dart';
import '../features/community/domain/usecases/toggle_post_like.dart';
import '../features/community/domain/usecases/get_group_messages.dart';
import '../features/community/domain/usecases/get_community_comments.dart';
import '../features/community/domain/usecases/is_post_liked.dart';
import '../features/community/presentation/viewmodels/community_viewmodel.dart';
import '../features/settings/data/repositories/in_memory_settings_repository.dart';
import '../features/settings/domain/usecases/update_member_profile.dart';
import '../features/settings/domain/usecases/get_member_profile.dart';
import '../features/settings/domain/usecases/get_notification_preferences.dart';
import '../features/settings/domain/usecases/update_notification_preference.dart';
import '../features/settings/presentation/viewmodels/settings_viewmodel.dart';
import '../features/market/domain/usecases/search_market_sectors.dart';
import '../features/market/presentation/viewmodels/search_viewmodel.dart';
import '../features/home/presentation/viewmodels/home_viewmodel.dart';

/// Application composition root: concrete data sources are wired here.
class AppDependencies {
  AppDependencies() {
    publicData = FirestorePublicData();
    final authRepository = InMemoryAuthRepository();
    authViewModel = AuthViewModel(
      signIn: SignIn(authRepository),
      registerAccount: RegisterAccount(authRepository),
    );
    final marketRepository = FirestoreMarketRepository(publicData);
    marketViewModel = MarketViewModel(
      GetMarketSectors(marketRepository),
      marketRepository,
    );
    searchViewModel = SearchViewModel(SearchMarketSectors(marketRepository));
    mapViewModel = MapViewModel(GetMarketMap(InMemoryMapRepository()));
    final communityRepository = InMemoryCommunityRepository();
    communityViewModel = CommunityViewModel(
      publicData: publicData,
      getGroupMessages: GetGroupMessages(communityRepository),
      getCommunityComments: GetCommunityComments(communityRepository),
      isPostLiked: IsPostLiked(communityRepository),
      addMessage: AddCommunityMessage(communityRepository),
      addComment: AddComment(communityRepository),
      toggleLike: TogglePostLike(communityRepository),
    );
    final settingsRepository = InMemorySettingsRepository();
    settingsViewModel = SettingsViewModel(
      getMemberProfile: GetMemberProfile(settingsRepository),
      getNotificationPreferences: GetNotificationPreferences(
        settingsRepository,
      ),
      updateMemberProfile: UpdateMemberProfile(settingsRepository),
      updateNotificationPreferenceUseCase: UpdateNotificationPreference(
        settingsRepository,
      ),
    );
    homeViewModel = HomeViewModel();
  }

  late final AuthViewModel authViewModel;
  late final FirestorePublicData publicData;
  late final MarketViewModel marketViewModel;
  late final SearchViewModel searchViewModel;
  late final MapViewModel mapViewModel;
  late final CommunityViewModel communityViewModel;
  late final SettingsViewModel settingsViewModel;
  late final HomeViewModel homeViewModel;
}
