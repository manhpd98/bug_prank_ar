import java.lang.reflect.Method;
import java.net.URL;
import java.net.URLClassLoader;

public class Test {
    public static void main(String[] args) throws Exception {
        URL[] urls = { new java.io.File("android/unityLibrary/unityLibrary/libs/unity-classes.jar").toURI().toURL() };
        URLClassLoader loader = new URLClassLoader(urls);
        Class<?> clazz = loader.loadClass("com.unity3d.player.UnityPlayer");
        System.out.println("Superclass: " + clazz.getSuperclass().getName());
        for (Method m : clazz.getMethods()) {
            System.out.println(m.getName() + " -> " + m.getReturnType().getName());
        }
    }
}
