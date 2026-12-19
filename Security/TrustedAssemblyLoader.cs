using System.Reflection;

namespace SnipCanvas.Security;

/// <summary>
/// Loads only the application's own, already trusted assembly by its runtime identity.
/// This deliberately does not accept paths, byte arrays, or caller-supplied assembly names.
/// </summary>
public static class TrustedAssemblyLoader
{
    /// <summary>
    /// Resolves the current application assembly through the runtime assembly loader.
    /// </summary>
    public static Assembly LoadApplicationAssembly() =>
        Assembly.Load(typeof(TrustedAssemblyLoader).Assembly.GetName());
}
