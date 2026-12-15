package ngo;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.servlet.ServletContext;

/**
 * The YouTube videos shown in the home page's "Stories" section.
 *
 * Set in web.xml as ngo.stories, one video per line:
 * <pre>
 *   https://youtu.be/VIDEO_ID | Title shown under the video
 * </pre>
 * Watch, share, Shorts and embed links all work. Blank lines and lines
 * starting with # are skipped, as is anything that isn't a YouTube video.
 * With no videos the section is not shown.
 */
public final class Stories {

    public static final int MAX = 6;
    static final int MAX_TITLE = 100;

    private static final Pattern BARE_ID = Pattern.compile("[A-Za-z0-9_-]{11}");
    private static final Pattern YOUTUBE = Pattern.compile(
            "(?i)^(?:https?://)?(?:www\\.|m\\.)?(?:youtube\\.com|youtube-nocookie\\.com|youtu\\.be)/.*");
    private static final Pattern URL_ID = Pattern.compile(
            "(?:youtu\\.be/|[?&]v=|/embed/|/shorts/|/live/)([A-Za-z0-9_-]{11})(?![A-Za-z0-9_-])");

    /** One video: its 11-character YouTube id and the title to show. */
    public static final class Story {
        public final String videoId;
        public final String title;

        Story(String videoId, String title) {
            this.videoId = videoId;
            this.title = title;
        }
    }

    private Stories() {
    }

    public static List<Story> from(ServletContext ctx) {
        return parse(ctx.getInitParameter("ngo.stories"));
    }

    public static List<Story> parse(String setting) {
        if (setting == null) {
            return Collections.emptyList();
        }
        List<Story> stories = new ArrayList<>();
        for (String line : setting.split("\\r?\\n")) {
            line = line.trim();
            if (line.isEmpty() || line.startsWith("#")) {
                continue;
            }
            int bar = line.indexOf('|');
            String link = (bar < 0 ? line : line.substring(0, bar)).trim();
            String title = bar < 0 ? "" : line.substring(bar + 1).trim();
            String id = videoId(link);
            if (id == null) {
                continue;
            }
            if (title.isEmpty()) {
                title = "Save Poor video";
            } else if (title.length() > MAX_TITLE) {
                title = title.substring(0, MAX_TITLE).trim();
            }
            stories.add(new Story(id, title));
            if (stories.size() == MAX) {
                break;
            }
        }
        return Collections.unmodifiableList(stories);
    }

    /** The video id from a YouTube link or a bare id, or null if there isn't one. */
    static String videoId(String link) {
        if (BARE_ID.matcher(link).matches()) {
            return link;
        }
        if (!YOUTUBE.matcher(link).matches()) {
            return null;
        }
        Matcher m = URL_ID.matcher(link);
        return m.find() ? m.group(1) : null;
    }
}
