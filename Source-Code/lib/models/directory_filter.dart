enum DirectorySortOption {
  nameAsc('Name (A-Z)'),
  nameDesc('Name (Z-A)'),
  unitAsc('Block & Door'),
  recentFirst('Recently Updated');

  const DirectorySortOption(this.label);

  final String label;
}

class DirectoryFilter {
  const DirectoryFilter({
    this.query = '',
    this.block,
    this.residencyType,
    this.role,
    this.bloodGroup,
    this.verifiedOnly = false,
    this.favoritesOnly = false,
    this.committeeOnly = false,
    this.activeOnly = false,
    this.sortBy = DirectorySortOption.nameAsc,
    this.groupByBlock = false,
  });

  final String query;
  final String? block;
  final String? residencyType;
  final String? role;
  final String? bloodGroup;
  final bool verifiedOnly;
  final bool favoritesOnly;
  final bool committeeOnly;
  final bool activeOnly;
  final DirectorySortOption sortBy;
  final bool groupByBlock;

  int get activeFacetCount {
    var count = 0;
    if (block != null) count++;
    if (residencyType != null) count++;
    if (role != null) count++;
    if (bloodGroup != null) count++;
    if (verifiedOnly) count++;
    if (favoritesOnly) count++;
    if (committeeOnly) count++;
    if (activeOnly) count++;
    return count;
  }

  bool get hasAnyFilter => query.trim().isNotEmpty || activeFacetCount > 0;

  DirectoryFilter copyWith({
    String? query,
    String? block,
    bool clearBlock = false,
    String? residencyType,
    bool clearResidencyType = false,
    String? role,
    bool clearRole = false,
    String? bloodGroup,
    bool clearBloodGroup = false,
    bool? verifiedOnly,
    bool? favoritesOnly,
    bool? committeeOnly,
    bool? activeOnly,
    DirectorySortOption? sortBy,
    bool? groupByBlock,
  }) {
    return DirectoryFilter(
      query: query ?? this.query,
      block: clearBlock ? null : (block ?? this.block),
      residencyType:
          clearResidencyType ? null : (residencyType ?? this.residencyType),
      role: clearRole ? null : (role ?? this.role),
      bloodGroup: clearBloodGroup ? null : (bloodGroup ?? this.bloodGroup),
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      committeeOnly: committeeOnly ?? this.committeeOnly,
      activeOnly: activeOnly ?? this.activeOnly,
      sortBy: sortBy ?? this.sortBy,
      groupByBlock: groupByBlock ?? this.groupByBlock,
    );
  }

  DirectoryFilter clearFacets() {
    return DirectoryFilter(
      query: '',
      sortBy: sortBy,
      groupByBlock: groupByBlock,
    );
  }
}
