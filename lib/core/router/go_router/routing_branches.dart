List<String> _navigationBranches(bool isMobileBreakpoint, bool showProfilesAction) =>
    isMobileBreakpoint ? ['home', 'settings'] : ['home', if (showProfilesAction) 'profiles', 'settings'];

String getNameOfBranch(bool isMobileBreakpoint, bool showProfilesAction, int index) =>
    _navigationBranches(isMobileBreakpoint, showProfilesAction)[index];

int getIndexOfBranch(bool isMobileBreakpoint, bool showProfilesAction, String name) =>
    _navigationBranches(isMobileBreakpoint, showProfilesAction).indexOf(name);
