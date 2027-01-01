{...}: {
  users.groups.nixosvmtest = {};
  users.users.nixosvmtest = {
    isSystemUser = true;
    group = "nixosvmtest";
    initialPassword = "test";
  };
}
