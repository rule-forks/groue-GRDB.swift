// TODO: Question the existence of this API. VirtualTableConfiguration was
// never able to be used by user-defined VirtualTableModule types, because
// `ifNotExists` has never been public.
public struct VirtualTableConfiguration {
    /// If true, existing objects must neither be replaced nor generate any error
    /// (even if they do not match the objects that would be created otherwise.)
    var ifNotExists: Bool

    /// If true, new objects must be created in the temp schema.
    var temporary: Bool
}
