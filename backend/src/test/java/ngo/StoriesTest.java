package ngo;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class StoriesTest {

    private static final String ID = "dQw4w9WgXcQ";

    @ParameterizedTest
    @ValueSource(strings = {
            "https://youtu.be/" + ID,
            "https://www.youtube.com/watch?v=" + ID,
            "https://www.youtube.com/shorts/" + ID,
            ID })
    void readsTheVideoIdFromEveryLinkForm(String link) {
        List<Stories.Story> stories = Stories.parse(link + " | Food drive");
        assertEquals(1, stories.size());
        assertEquals(ID, stories.get(0).videoId);
        assertEquals("Food drive", stories.get(0).title);
    }

    @Test
    void emptySettingMeansNoStories() {
        assertTrue(Stories.parse(null).isEmpty());
        assertTrue(Stories.parse("").isEmpty());
        assertTrue(Stories.parse("\n   \n# a comment\n").isEmpty());
    }

    @Test
    void nonYoutubeLinksAreIgnored() {
        assertTrue(Stories.parse("https://evil.example.com/watch?v=" + ID + " | x").isEmpty());
        assertTrue(Stories.parse("javascript:alert(1) | x").isEmpty());
    }

    @Test
    void missingTitleGetsADefault() {
        assertEquals("Save Poor video", Stories.parse("https://youtu.be/" + ID).get(0).title);
    }

    @Test
    void atMostSixStories() {
        StringBuilder many = new StringBuilder();
        for (int i = 0; i < 10; i++) {
            many.append("https://youtu.be/").append(ID).append(" | Video ").append(i).append('\n');
        }
        assertEquals(6, Stories.parse(many.toString()).size());
    }
}
