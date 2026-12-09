# Expression for dumping attributes.
let
  traverseAttrs =
    {
      attrs,
      filter,
      recurse,
      recursePath,
      curr ? [ ],
    }:
    builtins.concatLists (
      builtins.map (
        name:
        let
          value = (builtins.tryEval (attrs.${name})).value;
          path = curr ++ [ name ];
        in
        (
          if filter == null || filter value then
            [ path ]
          else
            [
              # drop attribute name
            ]
        )
        ++ (
          if
            (builtins.isAttrs value)
            && (
              ((builtins.isFunction recurse) && (recurse value))
              || ((builtins.isFunction recursePath) && (recursePath path))
            )
          then
            traverseAttrs {
              attrs = value;
              inherit filter recurse recursePath;
              curr = path;
            }
          else
            [ ]
        )
      ) (builtins.attrNames attrs)
    );
in
# We are opting into these arguments, instead of exposing the traverseAttrs API.
{
  attrs,
  filter ? null,
  # Function of the value, returning whether to recurse into it.
  recurse ? null,
  # Function of the attribute path (list of names), returning whether to recurse into it.
  # Used in addition to `recurse`, for attribute sets that aren't marked for recursion.
  recursePath ? null,
}:
traverseAttrs {
  inherit
    attrs
    filter
    recurse
    recursePath
    ;
}
